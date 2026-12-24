<?php

namespace App\Models;

use App\Enums\DealKind;
use App\Enums\DealParty;
use App\Enums\DealStatus;
use App\Enums\DeliveryMethod;
use App\Enums\PaymentMethod;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

/**
 * An offer, purchase, exchange or free-item request between two members.
 * Only DealService changes its status.
 */
#[Fillable(['conversation_id', 'item_id', 'buyer_id', 'seller_id', 'kind', 'status', 'amount_minor', 'top_up_minor', 'top_up_payer', 'currency', 'message', 'turn_user_id', 'delivery_method', 'payment_method', 'arrangement_note', 'expires_at', 'accepted_at', 'shipped_at', 'buyer_received_at', 'seller_received_at', 'completed_at', 'cancelled_at', 'cancelled_by', 'cancel_reason'])]
class Deal extends Model
{
    use HasFactory;

    protected static function booted(): void
    {
        static::creating(fn (Deal $deal) => $deal->ulid ??= (string) Str::ulid());
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<Conversation, $this>
     */
    public function conversation(): BelongsTo
    {
        return $this->belongsTo(Conversation::class);
    }

    /**
     * @return BelongsTo<Item, $this>
     */
    public function item(): BelongsTo
    {
        return $this->belongsTo(Item::class)->withTrashed();
    }

    /**
     * Items the buyer offers in an exchange.
     *
     * @return BelongsToMany<Item, $this>
     */
    public function offeredItems(): BelongsToMany
    {
        return $this->belongsToMany(Item::class, 'deal_items')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function buyer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'buyer_id')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function seller(): BelongsTo
    {
        return $this->belongsTo(User::class, 'seller_id')->withTrashed();
    }

    /**
     * @return HasMany<DealEvent, $this>
     */
    public function events(): HasMany
    {
        return $this->hasMany(DealEvent::class)->orderBy('id');
    }

    /**
     * @return HasMany<Review, $this>
     */
    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class);
    }

    /**
     * Whether this member is one of the two in the deal.
     */
    public function involves(?User $user): bool
    {
        return $user !== null && in_array($user->id, [$this->buyer_id, $this->seller_id], true);
    }

    /**
     * Which side this member is on.
     */
    public function partyOf(User $user): DealParty
    {
        return $user->id === $this->buyer_id ? DealParty::Buyer : DealParty::Seller;
    }

    /**
     * The member on the other side.
     */
    public function otherPartyId(User $user): int
    {
        return $user->id === $this->buyer_id ? $this->seller_id : $this->buyer_id;
    }

    /**
     * Whether this member has to answer now.
     */
    public function isTurnOf(User $user): bool
    {
        return $this->turn_user_id === $user->id;
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'kind' => DealKind::class,
            'status' => DealStatus::class,
            'top_up_payer' => DealParty::class,
            'delivery_method' => DeliveryMethod::class,
            'payment_method' => PaymentMethod::class,
            'amount_minor' => 'integer',
            'top_up_minor' => 'integer',
            'expires_at' => 'datetime',
            'accepted_at' => 'datetime',
            'shipped_at' => 'datetime',
            'buyer_received_at' => 'datetime',
            'seller_received_at' => 'datetime',
            'completed_at' => 'datetime',
            'cancelled_at' => 'datetime',
        ];
    }
}
