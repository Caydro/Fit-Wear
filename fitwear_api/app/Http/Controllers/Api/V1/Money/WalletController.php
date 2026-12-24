<?php

namespace App\Http\Controllers\Api\V1\Money;

use App\Enums\PayoutMethod;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Models\LedgerEntry;
use App\Models\Payout;
use App\Services\Money\Ledger;
use App\Services\Money\PayoutService;
use App\Support\Http\ApiResponse;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\URL;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;

/**
 * A member's money, withdrawals and invoices.
 */
class WalletController extends Controller
{
    public function __construct(private PayoutService $payouts, private Ledger $ledger) {}

    /**
     * What can be withdrawn and what is still held.
     */
    public function show(Request $request): JsonResponse
    {
        return ApiResponse::success($this->payouts->summary($request->user()));
    }

    /**
     * Wallet movements, newest first.
     */
    public function transactions(Request $request): JsonResponse
    {
        $wallet = $this->ledger->wallet($request->user(), (string) config('fitwear.currency.code'));
        $page = LedgerEntry::query()
            ->where('account_id', $wallet->id)
            ->with('transaction')
            ->orderByDesc('id')
            ->cursorPaginate(min(max($request->integer('per_page', 20), 1), (int) config('fitwear.pagination.max_per_page')));

        return ApiResponse::success(collect($page->items())->map(fn (LedgerEntry $entry): array => [
            'id' => $entry->id,
            'type' => $entry->transaction->type,
            'amount_minor' => $entry->credit_minor - $entry->debit_minor,
            'currency' => $wallet->currency,
            'at' => $entry->created_at?->toIso8601String(),
        ])->values(), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
        ]);
    }

    /**
     * This member's withdrawals.
     */
    public function payouts(Request $request): JsonResponse
    {
        $items = Payout::query()->where('user_id', $request->user()->id)->latest('id')->limit(50)->get();

        return ApiResponse::success($items->map(fn (Payout $payout): array => $this->presentPayout($payout))->values());
    }

    /**
     * Asks to withdraw money. The first ones are checked by an admin.
     */
    public function requestPayout(Request $request): JsonResponse
    {
        $data = $request->validate([
            'amount_minor' => ['required', 'integer', 'min:1'],
            'method' => ['required', Rule::enum(PayoutMethod::class)],
            'account_name' => ['required', 'string', 'max:100'],
            'bank_name' => ['required_if:method,bank_account', 'nullable', 'string', 'max:100'],
            'iban' => ['required_if:method,bank_account', 'nullable', 'string', 'regex:/^EG\d{27}$/'],
            'wallet_phone' => ['required_if:method,mobile_wallet', 'nullable', 'string', 'regex:/^(\+20|0)1[0125]\d{8}$/'],
        ]);

        $method = PayoutMethod::from($data['method']);
        $destination = array_filter([
            'account_name' => $data['account_name'],
            'bank_name' => $data['bank_name'] ?? null,
            'iban' => $data['iban'] ?? null,
            'wallet_phone' => $data['wallet_phone'] ?? null,
        ]);

        $payout = $this->payouts->request($request->user(), (int) $data['amount_minor'], $method, $destination);

        return ApiResponse::success($this->presentPayout($payout), __('messages.payouts.requested'), 201);
    }

    /**
     * This member's receipts and invoices.
     */
    public function invoices(Request $request): JsonResponse
    {
        $page = Invoice::query()->where('user_id', $request->user()->id)->orderByDesc('id')
            ->cursorPaginate(min(max($request->integer('per_page', 20), 1), (int) config('fitwear.pagination.max_per_page')));

        return ApiResponse::success(collect($page->items())->map(fn (Invoice $invoice): array => [
            'number' => $invoice->number,
            'type' => $invoice->type->value,
            'total' => ['amount_minor' => $invoice->total_minor, 'currency' => $invoice->currency],
            'issued_at' => $invoice->issued_at->toIso8601String(),
        ])->values(), meta: [
            'next_cursor' => $page->nextCursor()?->encode(),
            'per_page' => $page->perPage(),
            'has_more' => $page->hasMorePages(),
        ]);
    }

    /**
     * A short-lived link the app opens in the browser to view or save the PDF.
     */
    public function invoiceLink(Request $request, Invoice $invoice): JsonResponse
    {
        abort_unless($invoice->user_id === $request->user()->id, 404);

        return ApiResponse::success([
            'url' => URL::temporarySignedRoute('v1.invoices.download', now()->addMinutes(10), ['invoice' => $invoice->number]),
        ]);
    }

    /**
     * The PDF, through a signed link that expires.
     */
    public function download(Invoice $invoice): Response
    {
        $invoice->load('user');

        return Pdf::loadView('invoices.pdf', ['invoice' => $invoice])->download($invoice->number.'.pdf');
    }

    /**
     * @return array<string, mixed>
     */
    private function presentPayout(Payout $payout): array
    {
        $destination = $payout->destination;
        $last = $destination['iban'] ?? $destination['wallet_phone'] ?? '';

        return [
            'id' => $payout->ulid,
            'status' => $payout->status->value,
            'method' => $payout->method->value,
            'amount' => ['amount_minor' => $payout->amount_minor, 'currency' => $payout->currency],
            'fee' => ['amount_minor' => $payout->fee_minor, 'currency' => $payout->currency],
            'net' => ['amount_minor' => $payout->netMinor(), 'currency' => $payout->currency],
            // Only the last digits ever leave the server.
            'destination_hint' => $last === '' ? null : '•••'.substr($last, -4),
            'created_at' => $payout->created_at?->toIso8601String(),
            'paid_at' => $payout->paid_at?->toIso8601String(),
        ];
    }
}
