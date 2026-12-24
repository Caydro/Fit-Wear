<?php

namespace App\Services\Money;

use App\Enums\FeeKey;
use App\Services\Settings\FeeSettings;

/**
 * All money is integers in minor units (piastres). Rates are basis points. Rounding is
 * half-up on each fee, and VAT is charged on platform fees only.
 */
class FeeCalculator
{
    public function __construct(private FeeSettings $settings) {}

    /**
     * What a seller receives for a sale at [priceMinor].
     *
     * @return array{price_minor: int, commission_minor: int, commission_vat_minor: int, seller_receives_minor: int}
     */
    public function sellerPreview(int $priceMinor): array
    {
        $fees = $this->settings->current();
        $commission = max(
            self::percent($priceMinor, $fees[FeeKey::CommissionRateBps->value]),
            $fees[FeeKey::CommissionMinimumMinor->value],
        );
        // A commission can never exceed the price itself.
        $commission = min($commission, $priceMinor);
        $vat = self::percent($commission, $fees[FeeKey::VatRateBps->value]);
        $vat = min($vat, $priceMinor - $commission);

        return [
            'price_minor' => $priceMinor,
            'commission_minor' => $commission,
            'commission_vat_minor' => $vat,
            'seller_receives_minor' => $priceMinor - $commission - $vat,
        ];
    }

    /**
     * Buyer protection on an in-app payment of [amountMinor], and the VAT on that fee.
     *
     * @return array{fee_minor: int, vat_minor: int}
     */
    public function buyerProtection(int $amountMinor): array
    {
        if ($amountMinor <= 0) {
            return ['fee_minor' => 0, 'vat_minor' => 0];
        }
        $fees = $this->settings->current();
        $fee = self::percent($amountMinor, $fees[FeeKey::ProtectionRateBps->value]) + $fees[FeeKey::ProtectionFixedMinor->value];

        return ['fee_minor' => $fee, 'vat_minor' => self::percent($fee, $fees[FeeKey::VatRateBps->value])];
    }

    /**
     * A percentage of an amount in whole piastres.
     */
    public static function percent(int $amountMinor, int $basisPoints): int
    {
        return intdiv($amountMinor * $basisPoints + 5_000, 10_000);
    }
}
