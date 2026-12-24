<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Enums\OtpPurpose;
use App\Http\Controllers\Controller;
use App\Http\Requests\Me\PhoneRequest;
use App\Http\Resources\MeResource;
use App\Services\Auth\OtpService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;

/**
 * Adds or changes the phone number of a signed-in member (email or social accounts).
 * A verified phone is required before listing, chatting or making offers.
 */
class PhoneController extends Controller
{
    public function __construct(private OtpService $otp) {}

    /**
     * Sends a code to the new number.
     */
    public function send(PhoneRequest $request): JsonResponse
    {
        $result = $this->otp->send($request->validated('phone'), OtpPurpose::VerifyPhone, $request->ip());

        return ApiResponse::success($result, __('messages.otp.sent'), 202);
    }

    /**
     * Checks the code and saves the number.
     */
    public function verify(PhoneRequest $request): JsonResponse
    {
        $phone = $request->validated('phone');
        $this->otp->verify($phone, OtpPurpose::VerifyPhone, $request->validated('code'));

        $user = $request->user();
        $user->forceFill(['phone_e164' => $phone, 'phone_verified_at' => now()])->save();

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.phone_verified'));
    }
}
