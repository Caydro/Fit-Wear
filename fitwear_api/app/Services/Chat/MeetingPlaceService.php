<?php

namespace App\Services\Chat;

use App\Enums\MeetingPlaceStatus;
use App\Exceptions\ApiException;
use App\Models\Conversation;
use App\Models\MeetingPlace;
use App\Models\Message;
use App\Models\User;
use App\Support\Places\PlacesService;
use Illuminate\Support\Facades\DB;

/**
 * Agreeing on where to meet: one member suggests a place, the other accepts it and it is pinned.
 * An agreed place stays pinned until its replacement is accepted too.
 */
class MeetingPlaceService
{
    private const EARTH_RADIUS_KM = 6371.0;

    public function __construct(private ChatService $chat, private PlacesService $places) {}

    /**
     * A fair starting point for the map plus public places around it.
     *
     * Privacy: whoever knows one end and the middle can work out the other end. So the item side
     * is its public (moved) point, and the buyer side is rounded to a wide area, or only the city
     * from the public profile when the seller is the one asking.
     *
     * @return array{center: array{latitude: float, longitude: float}|null, places: list<array<string, mixed>>}
     */
    public function suggestions(Conversation $conversation, User $viewer): array
    {
        $item = $this->itemPoint($conversation);
        $buyer = $this->buyerArea($conversation, $viewer);
        $center = $item ?? $buyer;

        if ($item !== null && $buyer !== null
            && $this->distanceKm($item, $buyer) <= config('fitwear.meetings.max_midpoint_km')) {
            $center = [($item[0] + $buyer[0]) / 2, ($item[1] + $buyer[1]) / 2];
        }

        if ($center === null) {
            return ['center' => null, 'places' => []];
        }

        return [
            'center' => ['latitude' => round($center[0], 6), 'longitude' => round($center[1], 6)],
            'places' => $this->places->publicPlacesNear($center[0], $center[1]),
        ];
    }

    /**
     * Suggests a place; an earlier open suggestion is closed.
     */
    public function propose(Conversation $conversation, User $member, float $latitude, float $longitude, ?string $name): Message
    {
        $this->chat->assertCanSend($conversation, $member);
        // The address is looked up here rather than taken from the app, so it can't carry a phone number.
        $described = $this->places->reverseGeocode($latitude, $longitude);

        $place = DB::transaction(function () use ($conversation, $member, $latitude, $longitude, $name, $described): MeetingPlace {
            $this->lock($conversation);
            $conversation->meetingPlaces()
                ->where('status', MeetingPlaceStatus::Proposed)
                ->update(['status' => MeetingPlaceStatus::Closed]);

            return $conversation->meetingPlaces()->create([
                'proposed_by' => $member->id,
                'status' => MeetingPlaceStatus::Proposed,
                'latitude' => $latitude,
                'longitude' => $longitude,
                'name' => filled($name) ? trim((string) $name) : ($described['area'] ?? $described['city']['name'] ?? null),
                'address' => $described['address'] === null ? null : mb_substr($described['address'], 0, 255),
            ]);
        });

        return $this->chat->postMeetingCard($conversation, $place, $member, 'proposed');
    }

    /**
     * Pins the place. Only the other member may accept.
     */
    public function accept(Conversation $conversation, MeetingPlace $place, User $member): Message
    {
        $this->chat->assertCanSend($conversation, $member);

        DB::transaction(function () use ($conversation, $place, $member): void {
            $this->lock($conversation);
            $place->refresh();
            if ($place->status !== MeetingPlaceStatus::Proposed) {
                throw new ApiException(409, __('messages.meeting.changed'), 'meeting_changed');
            }
            if ($place->proposed_by === $member->id) {
                throw new ApiException(422, __('messages.meeting.own_suggestion'), 'own_suggestion');
            }

            $conversation->meetingPlaces()
                ->where('status', MeetingPlaceStatus::Accepted)
                ->update(['status' => MeetingPlaceStatus::Closed]);
            $place->forceFill(['status' => MeetingPlaceStatus::Accepted, 'accepted_at' => now()])->save();
        });

        return $this->chat->postMeetingCard($conversation, $place, $member, 'accepted');
    }

    /**
     * Declines the other member's suggestion, withdraws your own, or unpins an agreed place.
     */
    public function close(Conversation $conversation, MeetingPlace $place, User $member): Message
    {
        $this->chat->assertCanSend($conversation, $member);

        $event = DB::transaction(function () use ($conversation, $place, $member): string {
            $this->lock($conversation);
            $place->refresh();
            $event = match (true) {
                $place->status === MeetingPlaceStatus::Closed => throw new ApiException(409, __('messages.meeting.changed'), 'meeting_changed'),
                $place->status === MeetingPlaceStatus::Accepted => 'removed',
                $place->proposed_by === $member->id => 'withdrawn',
                default => 'declined',
            };
            $place->forceFill(['status' => MeetingPlaceStatus::Closed])->save();

            return $event;
        });

        return $this->chat->postMeetingCard($conversation, $place, $member, $event);
    }

    /**
     * Two taps at once (both suggest, or accept while the other withdraws) take turns on this row.
     */
    private function lock(Conversation $conversation): void
    {
        Conversation::query()->whereKey($conversation->id)->lockForUpdate()->first(['id']);
    }

    /**
     * @return array{0: float, 1: float}|null
     */
    private function itemPoint(Conversation $conversation): ?array
    {
        $item = $conversation->item;

        return match (true) {
            $item->public_latitude !== null && $item->public_longitude !== null => [$item->public_latitude, $item->public_longitude],
            $item->city !== null => [$item->city->latitude, $item->city->longitude],
            default => null,
        };
    }

    /**
     * @return array{0: float, 1: float}|null
     */
    private function buyerArea(Conversation $conversation, User $viewer): ?array
    {
        $buyer = $conversation->buyer;
        $address = $viewer->id === $buyer->id
            ? $buyer->addresses()->orderByDesc('is_default')->orderBy('id')->first()
            : null;

        if ($address !== null) {
            // A fixed grid, not random noise: asking again never narrows it down.
            $grid = (float) config('fitwear.meetings.area_grid_degrees');

            return [round($address->latitude / $grid) * $grid, round($address->longitude / $grid) * $grid];
        }

        $city = $buyer->profile?->city;

        return $city === null ? null : [$city->latitude, $city->longitude];
    }

    /**
     * @param  array{0: float, 1: float}  $from
     * @param  array{0: float, 1: float}  $to
     */
    private function distanceKm(array $from, array $to): float
    {
        $dLat = deg2rad($to[0] - $from[0]);
        $dLng = deg2rad($to[1] - $from[1]);
        $a = sin($dLat / 2) ** 2 + cos(deg2rad($from[0])) * cos(deg2rad($to[0])) * sin($dLng / 2) ** 2;

        return 2 * self::EARTH_RADIUS_KM * asin(min(1.0, sqrt($a)));
    }
}
