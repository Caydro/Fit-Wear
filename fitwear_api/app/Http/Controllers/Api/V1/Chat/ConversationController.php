<?php

namespace App\Http\Controllers\Api\V1\Chat;

use App\Enums\ItemStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\ConversationResource;
use App\Http\Resources\MessageResource;
use App\Models\Conversation;
use App\Models\Item;
use App\Services\Chat\ChatService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * The inbox and the messages in a chat.
 */
class ConversationController extends Controller
{
    public const RELATIONS = ['item.media', 'item.sizeValue', 'item.city', 'buyer.profile.city', 'buyer.media', 'seller.profile.city', 'seller.media', 'latestMessage.sender', 'latestMessage.deal', 'latestMessage.meetingPlace.proposer', 'openMeetingPlaces.proposer'];

    public function __construct(private ChatService $chat) {}

    /**
     * Inbox: chats with any message, newest activity first.
     */
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
        ]);
        $user = $request->user();

        $page = Conversation::query()
            ->withUnreadFor($user)
            ->with(self::RELATIONS)
            ->where(fn ($q) => $q->where('buyer_id', $user->id)->orWhere('seller_id', $user->id))
            ->whereNotNull('last_message_at')
            ->orderByDesc('last_message_at')
            ->orderByDesc('id')
            ->cursorPaginate((int) ($data['per_page'] ?? config('fitwear.pagination.default_per_page')));

        return ApiResponse::success(ConversationResource::collection($page->items())->resolve($request), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
        ]);
    }

    /**
     * "Message the seller": opens (or reuses) the chat about an item.
     */
    public function store(Request $request, Item $item): JsonResponse
    {
        abort_unless(in_array($item->status, [ItemStatus::Active, ItemStatus::Reserved], true), 404);
        $conversation = $this->chat->conversationFor($item, $request->user());

        return ApiResponse::success($this->present($request, $conversation));
    }

    /**
     * One chat, for its two members only.
     */
    public function show(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);

        return ApiResponse::success($this->present($request, $conversation));
    }

    /**
     * Messages, newest first; pass `before` (a message id) for older ones.
     */
    public function messages(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);
        $data = $request->validate([
            'before' => ['nullable', 'string', 'size:26'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
        ]);
        $perPage = (int) ($data['per_page'] ?? config('fitwear.pagination.max_per_page'));

        $beforeId = isset($data['before'])
            ? $conversation->messages()->where('ulid', $data['before'])->value('id')
            : null;

        $rows = $conversation->messages()
            ->with(['sender', 'deal', 'media', 'meetingPlace.proposer'])
            ->when($beforeId !== null, fn ($q) => $q->where('id', '<', $beforeId))
            ->orderByDesc('id')
            ->limit($perPage + 1)
            ->get();

        $hasMore = $rows->count() > $perPage;
        $messages = $rows->take($perPage)->each(fn ($message) => $message->setRelation('conversation', $conversation));

        return ApiResponse::success(MessageResource::collection($messages)->resolve($request), meta: [
            'next_cursor' => $hasMore ? $messages->last()?->ulid : null,
            'has_more' => $hasMore,
            'per_page' => $perPage,
        ]);
    }

    /**
     * Sends a text or a photo.
     */
    public function send(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);
        $data = $request->validate([
            'body' => ['required_without:photo', 'nullable', 'string', 'max:'.config('fitwear.deals.message_max')],
            // The size in pixels is checked first: opening a huge picture would exhaust the server's memory.
            'photo' => ['required_without:body', 'nullable', 'image', 'mimes:jpeg,png,webp', 'max:10240', 'dimensions:max_width=8000,max_height=8000'],
        ]);

        $message = $request->hasFile('photo')
            ? $this->chat->sendPhoto($conversation, $request->user(), $request->file('photo'))
            : $this->chat->sendText($conversation, $request->user(), (string) $data['body']);

        $message->load(['sender', 'deal', 'media'])->setRelation('conversation', $conversation);

        return ApiResponse::success((new MessageResource($message))->resolve($request), status: 201);
    }

    /**
     * Marks everything in the chat as read.
     */
    public function read(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);
        $this->chat->markRead($conversation, $request->user());

        return ApiResponse::success(null);
    }

    /**
     * Tells the other member that this one is writing.
     */
    public function typing(Request $request, Conversation $conversation): JsonResponse
    {
        abort_unless($conversation->involves($request->user()), 404);
        $this->chat->typing($conversation, $request->user());

        return ApiResponse::success(null);
    }

    /**
     * Total unread messages for the tab badge.
     */
    public function unread(Request $request): JsonResponse
    {
        $user = $request->user();
        $total = (int) Conversation::query()
            ->withUnreadFor($user)
            ->where(fn ($q) => $q->where('buyer_id', $user->id)->orWhere('seller_id', $user->id))
            ->whereNotNull('last_message_at')
            ->get()
            ->sum('unread_count');

        return ApiResponse::success(['unread' => $total]);
    }

    /**
     * @return array<string, mixed>
     */
    private function present(Request $request, Conversation $conversation): array
    {
        return (new ConversationResource($conversation->load(self::RELATIONS)))->resolve($request);
    }
}
