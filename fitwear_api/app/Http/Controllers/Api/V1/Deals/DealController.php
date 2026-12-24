<?php

namespace App\Http\Controllers\Api\V1\Deals;

use App\Enums\DealKind;
use App\Enums\DealParty;
use App\Enums\DealStatus;
use App\Enums\DeliveryMethod;
use App\Enums\PaymentMethod;
use App\Http\Controllers\Controller;
use App\Http\Resources\DealResource;
use App\Http\Resources\ReviewResource;
use App\Models\Deal;
use App\Models\Item;
use App\Services\Deals\DealService;
use App\Services\Deals\ReviewService;
use App\Support\Http\ApiResponse;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Everything two members do with a deal. The rules are in DealService.
 */
class DealController extends Controller
{
    private const RELATIONS = ['conversation', 'item.media', 'item.sizeValue', 'item.city', 'buyer.profile.city', 'buyer.media', 'seller.profile.city', 'seller.media', 'reviews'];

    public function __construct(private DealService $deals) {}

    /**
     * My deals: buying or selling, open or finished, most recently changed first.
     */
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'role' => ['nullable', Rule::in(['buying', 'selling'])],
            'state' => ['nullable', Rule::in(['open', 'closed'])],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
        ]);
        $user = $request->user();

        $page = Deal::query()
            ->with(self::RELATIONS)
            ->when(($data['role'] ?? null) === 'buying', fn (Builder $q) => $q->where('buyer_id', $user->id))
            ->when(($data['role'] ?? null) === 'selling', fn (Builder $q) => $q->where('seller_id', $user->id))
            ->when(! isset($data['role']), fn (Builder $q) => $q->where(fn (Builder $w) => $w->where('buyer_id', $user->id)->orWhere('seller_id', $user->id)))
            ->when(isset($data['state']), fn (Builder $q) => ($data['state'] === 'open')
                ? $q->whereIn('status', DealStatus::values(DealStatus::open()))
                : $q->whereNotIn('status', DealStatus::values(DealStatus::open())))
            ->orderByDesc('id')
            ->cursorPaginate((int) ($data['per_page'] ?? config('fitwear.pagination.default_per_page')));

        return ApiResponse::success(DealResource::collection($page->items())->resolve($request), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
        ]);
    }

    /**
     * One deal, for its two members only.
     */
    public function show(Request $request, Deal $deal): JsonResponse
    {
        abort_unless($deal->involves($request->user()), 404);

        return ApiResponse::success($this->present($request, $deal));
    }

    /**
     * Starts a deal for an item.
     */
    public function store(Request $request, Item $item): JsonResponse
    {
        $data = $request->validate([
            'kind' => ['required', Rule::enum(DealKind::class)],
            'amount_minor' => ['nullable', 'integer', 'min:1'],
            'offered_item_ids' => ['nullable', 'array', 'max:'.config('fitwear.deals.max_exchange_items')],
            'offered_item_ids.*' => ['string', 'size:26'],
            'top_up_minor' => ['nullable', 'integer', 'min:0'],
            'top_up_payer' => ['nullable', Rule::enum(DealParty::class)],
            'message' => ['nullable', 'string', 'max:500'],
        ]);

        $deal = $this->deals->open($request->user(), $item, $data);

        return ApiResponse::success($this->present($request, $deal), __('messages.deals.sent'), 201);
    }

    /**
     * Answers with different terms.
     */
    public function counter(Request $request, Deal $deal): JsonResponse
    {
        $data = $request->validate([
            'amount_minor' => ['nullable', 'integer', 'min:1'],
            'offered_item_ids' => ['nullable', 'array', 'min:1', 'max:'.config('fitwear.deals.max_exchange_items')],
            'offered_item_ids.*' => ['string', 'size:26'],
            'top_up_minor' => ['nullable', 'integer', 'min:0'],
            'top_up_payer' => ['nullable', Rule::enum(DealParty::class)],
        ]);

        return ApiResponse::success($this->present($request, $this->deals->counter($request->user(), $deal, $data)), __('messages.deals.countered'));
    }

    /**
     * Agrees to the terms and reserves the items.
     */
    public function accept(Request $request, Deal $deal): JsonResponse
    {
        return ApiResponse::success($this->present($request, $this->deals->accept($request->user(), $deal)), __('messages.deals.accepted'));
    }

    /**
     * Refuses the terms.
     */
    public function decline(Request $request, Deal $deal): JsonResponse
    {
        return ApiResponse::success($this->present($request, $this->deals->decline($request->user(), $deal)), __('messages.deals.declined'));
    }

    /**
     * Withdraws an offer or stops an agreed deal. Paid money goes back.
     */
    public function cancel(Request $request, Deal $deal): JsonResponse
    {
        $data = $request->validate(['reason' => ['nullable', 'string', 'max:300']]);

        return ApiResponse::success($this->present($request, $this->deals->cancel($request->user(), $deal, $data['reason'] ?? null)), __('messages.deals.cancelled'));
    }

    /**
     * Chooses how the item changes hands and how it is paid.
     */
    public function arrange(Request $request, Deal $deal): JsonResponse
    {
        $data = $request->validate([
            'delivery_method' => ['required', Rule::enum(DeliveryMethod::class)],
            'payment_method' => ['nullable', Rule::enum(PaymentMethod::class)],
            'note' => ['nullable', 'string', 'max:500'],
        ]);

        $deal = $this->deals->arrange(
            $request->user(),
            $deal,
            DeliveryMethod::from($data['delivery_method']),
            isset($data['payment_method']) ? PaymentMethod::from($data['payment_method']) : null,
            $data['note'] ?? null,
        );

        return ApiResponse::success($this->present($request, $deal), __('messages.deals.scheduled'));
    }

    /**
     * The seller sent the item.
     */
    public function ship(Request $request, Deal $deal): JsonResponse
    {
        return ApiResponse::success($this->present($request, $this->deals->markShipped($request->user(), $deal)), __('messages.deals.shipped'));
    }

    /**
     * The item arrived; this releases the money to the seller.
     */
    public function received(Request $request, Deal $deal): JsonResponse
    {
        return ApiResponse::success($this->present($request, $this->deals->confirmReceived($request->user(), $deal)), __('messages.deals.received'));
    }

    /**
     * Stars and a comment about the other member.
     */
    public function review(Request $request, Deal $deal, ReviewService $reviews): JsonResponse
    {
        $data = $request->validate([
            'rating' => ['required', 'integer', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:500'],
        ]);

        $review = $reviews->create($request->user(), $deal, (int) $data['rating'], $data['comment'] ?? null);

        return ApiResponse::success(new ReviewResource($review->load('reviewer')), __('messages.reviews.thanks'), 201);
    }

    /**
     * @return array<string, mixed>
     */
    private function present(Request $request, Deal $deal): array
    {
        $deal->load([...self::RELATIONS, 'offeredItems.media', 'offeredItems.sizeValue', 'offeredItems.city', 'events']);

        return (new DealResource($deal))->resolve($request);
    }
}
