<?php

namespace App\Services\Chat;

use App\Enums\MeetingPlaceStatus;
use App\Enums\MessageType;
use App\Events\ConversationRead;
use App\Events\MessageSent;
use App\Events\UserTyping;
use App\Exceptions\ApiException;
use App\Models\Conversation;
use App\Models\Deal;
use App\Models\Item;
use App\Models\MeetingPlace;
use App\Models\Message;
use App\Models\User;
use App\Notifications\NewMessage;
use App\Support\Media\PhotoCleaner;
use App\Support\Realtime\Realtime;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

/**
 * Sending, reading and hiding contact details in chats.
 */
class ChatService
{
    private const PHOTO_MAX_EDGE = 2048;

    public function __construct(private ContactMasker $masker) {}

    /**
     * The chat between [buyer] and the owner of [item], created on first contact.
     */
    public function conversationFor(Item $item, User $buyer): Conversation
    {
        if ($item->user_id === $buyer->id) {
            throw new ApiException(422, __('messages.chat.own_item'), 'own_item');
        }

        $this->assertNotBlocked($buyer, $item->user);

        return Conversation::query()->firstOrCreate(
            ['item_id' => $item->id, 'buyer_id' => $buyer->id],
            ['seller_id' => $item->user_id],
        );
    }

    /**
     * Sends a text and tells the other member.
     */
    public function sendText(Conversation $conversation, User $sender, string $body): Message
    {
        $this->assertCanSend($conversation, $sender);

        $message = $conversation->messages()->create([
            'sender_id' => $sender->id,
            'type' => MessageType::Text,
            'body' => trim($body),
        ]);

        return $this->delivered($conversation, $message, $sender, $this->preview($conversation, $message->body));
    }

    /**
     * Sends a photo, without the place it was taken.
     */
    public function sendPhoto(Conversation $conversation, User $sender, UploadedFile $photo): Message
    {
        $this->assertCanSend($conversation, $sender);

        $message = DB::transaction(function () use ($conversation, $sender, $photo): Message {
            $message = $conversation->messages()->create([
                'sender_id' => $sender->id,
                'type' => MessageType::Photo,
            ]);
            PhotoCleaner::using($photo, self::PHOTO_MAX_EDGE, fn (string $path) => $message->addMedia($path)
                ->usingFileName($message->ulid.'.jpg')
                ->toMediaCollection('photo'));

            return $message;
        });

        $locale = $conversation->otherParty($sender)->locale ?? config('app.locale');

        return $this->delivered($conversation, $message, $sender, __('messages.chat.photo_preview', [], $locale));
    }

    /**
     * A deal card in the chat (offers, counters, acceptance...) with the terms at that moment.
     * No push here: DealActivity covers it.
     */
    public function postDealCard(Deal $deal, ?User $actor, string $event): Message
    {
        $message = $deal->conversation->messages()->create([
            'sender_id' => $actor?->id,
            'type' => MessageType::Deal,
            'deal_id' => $deal->id,
            'body' => json_encode([
                'event' => $event,
                'kind' => $deal->kind->value,
                'amount_minor' => $deal->amount_minor,
                'top_up_minor' => $deal->top_up_minor,
                'top_up_payer' => $deal->top_up_payer?->value,
                'currency' => $deal->currency,
                'offered_count' => $deal->offeredItems()->count(),
            ]),
        ]);
        $deal->conversation->forceFill(['last_message_at' => $message->created_at])->save();
        if ($event === 'completed') {
            // The meeting happened: don't leave its place pinned over the chat.
            $deal->conversation->openMeetingPlaces()->update(['status' => MeetingPlaceStatus::Closed]);
        }
        Realtime::send(new MessageSent($message->setRelation('conversation', $deal->conversation)));

        return $message;
    }

    /**
     * A meeting-place card in the chat, with a push to the other member.
     *
     * @param  'proposed'|'accepted'|'declined'|'withdrawn'|'removed'  $event
     */
    public function postMeetingCard(Conversation $conversation, MeetingPlace $place, User $actor, string $event): Message
    {
        $message = $conversation->messages()->create([
            'sender_id' => $actor->id,
            'type' => MessageType::Meeting,
            'meeting_place_id' => $place->id,
            'body' => $event,
        ]);
        $message->setRelation('meetingPlace', $place->setRelation('conversation', $conversation));

        $locale = $conversation->otherParty($actor)->locale ?? config('app.locale');
        $preview = __('messages.meeting.push.'.$event, [
            'place' => $this->preview($conversation, $place->name) ?: __('messages.meeting.pinned_point', [], $locale),
        ], $locale);

        return $this->delivered($conversation, $message, $actor, $preview);
    }

    /**
     * Everything so far is read; the other member sees it live.
     */
    public function markRead(Conversation $conversation, User $reader): void
    {
        $column = $reader->id === $conversation->buyer_id ? 'buyer_last_read_at' : 'seller_last_read_at';
        $now = now();
        $conversation->forceFill([$column => $now])->save();
        Realtime::send(new ConversationRead($conversation->ulid, $reader->ulid, $now->toIso8601String()));
    }

    /**
     * Shows "typing..." to the other member.
     */
    public function typing(Conversation $conversation, User $user): void
    {
        Realtime::send(new UserTyping($conversation->ulid, $user->ulid));
    }

    /**
     * Text as the viewer sees it: contact details hidden until a deal is accepted.
     */
    public function visibleBody(Conversation $conversation, ?string $body): ?string
    {
        if ($body === null || $conversation->contact_unlocked_at !== null) {
            return $body;
        }

        return $this->masker->mask($body);
    }

    /**
     * Messages from the other side since this member last looked.
     */
    public function unreadCountFor(Conversation $conversation, User $user): int
    {
        $lastRead = $conversation->lastReadAtFor($user);

        return $conversation->messages()
            ->where(fn ($q) => $q->whereNull('sender_id')->orWhere('sender_id', '!=', $user->id))
            ->when($lastRead !== null, fn ($q) => $q->where('created_at', '>', $lastRead))
            ->count();
    }

    private function delivered(Conversation $conversation, Message $message, User $sender, string $preview): Message
    {
        $conversation->forceFill([
            'last_message_at' => $message->created_at,
            ($sender->id === $conversation->buyer_id ? 'buyer_last_read_at' : 'seller_last_read_at') => $message->created_at,
        ])->save();

        $message->setRelation('conversation', $conversation)->setRelation('sender', $sender);
        Realtime::send(new MessageSent($message));
        $conversation->otherParty($sender)->notify(new NewMessage($message, $preview));

        return $message;
    }

    private function preview(Conversation $conversation, ?string $body): string
    {
        return (string) $this->visibleBody($conversation, $body);
    }

    /**
     * Only the two members, with a verified phone, and neither blocked by the other.
     */
    public function assertCanSend(Conversation $conversation, User $sender): void
    {
        if (! $conversation->involves($sender)) {
            throw new ApiException(404, __('messages.not_found'), 'not_found');
        }
        if ($sender->phone_verified_at === null) {
            throw new ApiException(403, __('messages.chat.phone_required'), 'phone_unverified');
        }

        $this->assertNotBlocked($sender, $conversation->otherParty($sender));
    }

    private function assertNotBlocked(User $user, ?User $other): void
    {
        if ($other !== null && $user->isBlockedWith($other)) {
            throw new ApiException(403, __('messages.chat.blocked'), 'blocked');
        }
    }
}
