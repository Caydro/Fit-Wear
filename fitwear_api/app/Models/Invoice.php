<?php

namespace App\Models;

use App\Enums\InvoiceType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A receipt or commission invoice. Numbers run without gaps, as tax rules ask.
 */
#[Fillable(['number', 'type', 'user_id', 'payment_id', 'deal_id', 'currency', 'lines', 'subtotal_minor', 'vat_minor', 'total_minor', 'issued_at'])]
class Invoice extends Model
{
    /** Invoices carry their own issued_at and never change once issued. */
    public $timestamps = false;

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    /**
     * @return BelongsTo<Payment, $this>
     */
    public function payment(): BelongsTo
    {
        return $this->belongsTo(Payment::class);
    }

    /**
     * @return BelongsTo<Deal, $this>
     */
    public function deal(): BelongsTo
    {
        return $this->belongsTo(Deal::class);
    }

    public function getRouteKeyName(): string
    {
        return 'number';
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'type' => InvoiceType::class,
            'lines' => 'array',
            'subtotal_minor' => 'integer',
            'vat_minor' => 'integer',
            'total_minor' => 'integer',
            'issued_at' => 'datetime',
        ];
    }
}
