<?php

namespace App\Http\Controllers\Api\V1\Money;

use App\Enums\DealStatus;
use App\Enums\DisputeReason;
use App\Enums\PaymentStatus;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Resources\DealResource;
use App\Models\Deal;
use App\Models\Payment;
use App\Services\Deals\DealService;
use App\Services\Money\PaymentService;
use App\Support\Http\ApiResponse;
use App\Support\Payments\FakeGateway;
use App\Support\Payments\PaymentGateway;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\URL;
use Illuminate\Validation\Rule;

/**
 * Paying for a deal, disputes, and messages from the payment provider.
 */
class PaymentController extends Controller
{
    public function __construct(private PaymentService $payments, private DealService $deals) {}

    /**
     * Opens (or reuses) the hosted checkout for the member who pays.
     */
    public function pay(Request $request, Deal $deal): JsonResponse
    {
        abort_unless($deal->involves($request->user()), 404);
        if ($deal->status !== DealStatus::AwaitingPayment) {
            throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
        }

        $payment = $this->payments->checkout($deal, $request->user());

        return ApiResponse::success([
            'payment_id' => $payment->ulid,
            'checkout_url' => $payment->checkout_url,
            'return_url' => route('v1.payments.return'),
            'expires_at' => $payment->expires_at?->toIso8601String(),
            'total' => ['amount_minor' => $payment->total_minor, 'currency' => $payment->currency],
        ]);
    }

    /**
     * Reports a problem; the money stays held until an admin decides.
     */
    public function dispute(Request $request, Deal $deal): JsonResponse
    {
        $data = $request->validate([
            'reason' => ['required', Rule::enum(DisputeReason::class)],
            'details' => ['nullable', 'string', 'max:2000'],
        ]);

        $deal = $this->deals->openDispute($request->user(), $deal, DisputeReason::from($data['reason']), $data['details'] ?? null);

        return ApiResponse::success((new DealResource($deal))->resolve($request), __('messages.disputes.opened'));
    }

    /**
     * The problem is solved, so the deal continues.
     */
    public function withdrawDispute(Request $request, Deal $deal): JsonResponse
    {
        $deal = $this->deals->withdrawDispute($request->user(), $deal);

        return ApiResponse::success((new DealResource($deal))->resolve($request), __('messages.disputes.withdrawn'));
    }

    /**
     * Provider callback. Signed by the provider; repeats are ignored.
     */
    public function webhook(Request $request, string $gateway, PaymentGateway $provider): JsonResponse
    {
        abort_unless($gateway === $provider->name(), 404);

        $payment = $this->payments->handleWebhook($request, fn (Payment $paid) => $this->deals->paymentReceived($paid));
        if ($payment === null && $provider->parseWebhook($request) === null) {
            return response()->json(['success' => false], 401);
        }

        return response()->json(['success' => true]);
    }

    /**
     * Where the hosted checkout sends the buyer back; the app closes its browser here.
     */
    public function return(): Response
    {
        return response()->view('payments.return');
    }

    /**
     * Local checkout page of the fake gateway (development only, signed link).
     */
    public function fakeShow(Payment $payment, PaymentGateway $provider): Response
    {
        abort_unless($provider instanceof FakeGateway && $payment->status === PaymentStatus::Pending, 404);

        return response()->view('payments.fake', [
            'payment' => $payment,
            'payUrl' => URL::temporarySignedRoute('v1.payments.fake.complete', now()->addMinutes(30), ['payment' => $payment->ulid, 'success' => 1]),
            'declineUrl' => URL::temporarySignedRoute('v1.payments.fake.complete', now()->addMinutes(30), ['payment' => $payment->ulid, 'success' => 0]),
        ]);
    }

    /**
     * Posts a signed fake webhook, exactly like a real provider would.
     */
    public function fakeComplete(Request $request, Payment $payment, PaymentGateway $provider): RedirectResponse
    {
        abort_unless($provider instanceof FakeGateway, 404);

        $body = json_encode([
            'transaction_id' => 'fake_txn_'.$payment->ulid,
            'reference' => $payment->ulid,
            'success' => $request->boolean('success'),
            'amount_minor' => $payment->total_minor,
            'currency' => $payment->currency,
        ]);
        $webhook = Request::create(route('v1.payments.webhook', ['gateway' => 'fake']), 'POST', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_'.strtoupper(str_replace('-', '_', FakeGateway::SIGNATURE_HEADER)) => $provider->sign((string) $body),
        ], $body);
        $this->payments->handleWebhook($webhook, fn (Payment $paid) => $this->deals->paymentReceived($paid));

        return redirect()->route('v1.payments.return');
    }
}
