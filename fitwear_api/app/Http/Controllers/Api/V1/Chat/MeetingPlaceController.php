<?php

namespace App\Http\Controllers\Api\V1\Chat;

use App\Http\Controllers\Controller;
use App\Http\Resources\ConversationResource;
use App\Http\Resources\MessageResource;
use App\Models\Conversation;
use App\Models\MeetingPlace;
use App\Models\Message;
use App\Services\Chat\MeetingPlaceService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Agreeing in a chat on where to meet.
 */
class MeetingPlaceController extends Controller
{
    public function __construct(private MeetingPlaceService $meetings) {}

    /**
     * Where to start the map (roughly between the two) and public places around it.
     */
    public function suggestions(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);

        return ApiResponse::success($this->meetings->suggestions($conversation, $request->user()));
    }

    /**
     * Suggests a place to the other member.
     */
    public function store(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);
        $data = $request->validate([
            'latitude' => ['required', 'numeric', 'between:-90,90'],
            'longitude' => ['required', 'numeric', 'between:-180,180'],
            'name' => ['nullable', 'string', 'max:120'],
        ]);

        $message = $this->meetings->propose(
            $conversation,
            $request->user(),
            (float) $data['latitude'],
            (float) $data['longitude'],
            $data['name'] ?? null,
        );

        return $this->respond($request, $conversation, $message, 201);
    }

    /**
     * Agrees to the other member's suggestion, which pins it.
     */
    public function accept(Request $request, Conversation $conversation, MeetingPlace $meetingPlace): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);

        return $this->respond($request, $conversation, $this->meetings->accept($conversation, $meetingPlace, $request->user()));
    }

    /**
     * Decline, withdraw or unpin.
     */
    public function destroy(Request $request, Conversation $conversation, MeetingPlace $meetingPlace): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);

        return $this->respond($request, $conversation, $this->meetings->close($conversation, $meetingPlace, $request->user()));
    }

    /**
     * The new chat card plus the refreshed chat header, so the app needs no second request.
     */
    private function respond(Request $request, Conversation $conversation, Message $message, int $status = 200): JsonResponse
    {
        return ApiResponse::success([
            'message' => (new MessageResource($message))->resolve($request),
            'conversation' => (new ConversationResource($conversation->load(ConversationController::RELATIONS)))->resolve($request),
        ], status: $status);
    }
}
