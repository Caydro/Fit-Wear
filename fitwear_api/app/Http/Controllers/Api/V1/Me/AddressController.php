<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\AddressRequest;
use App\Http\Resources\AddressResource;
use App\Models\Address;
use App\Services\Geo\NearestCityResolver;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

/**
 * A member's saved places. Never shown to anyone else.
 */
class AddressController extends Controller
{
    public function __construct(private NearestCityResolver $cities) {}

    /**
     * All places of this member.
     */
    public function index(Request $request): JsonResponse
    {
        $addresses = $request->user()->addresses()->with('city')->orderByDesc('is_default')->orderBy('id')->get();

        return ApiResponse::success(AddressResource::collection($addresses)->resolve($request));
    }

    /**
     * Saves a place, up to a limit.
     */
    public function store(AddressRequest $request): JsonResponse
    {
        $user = $request->user();

        if ($user->addresses()->count() >= AddressRequest::MAX_ADDRESSES) {
            throw ValidationException::withMessages(['label' => __('messages.profile.too_many_addresses', ['max' => AddressRequest::MAX_ADDRESSES])]);
        }

        $address = DB::transaction(function () use ($user, $request): Address {
            $data = $request->validated();
            // The first saved place becomes the default automatically.
            $isDefault = ($data['is_default'] ?? false) || ! $user->addresses()->exists();

            if ($isDefault) {
                $user->addresses()->update(['is_default' => false]);
            }

            return $user->addresses()->create([
                ...$data,
                'is_default' => $isDefault,
                'city_id' => $this->cities->resolve((float) $data['latitude'], (float) $data['longitude'])?->id,
            ]);
        });

        return ApiResponse::success(AddressResource::make($address->load('city'))->resolve($request), __('messages.profile.address_saved'), 201);
    }

    /**
     * Changes a place.
     */
    public function update(AddressRequest $request, Address $address): JsonResponse
    {
        Gate::authorize('update', $address);

        DB::transaction(function () use ($request, $address): void {
            $data = $request->validated();

            if (($data['is_default'] ?? false) === true) {
                $address->user->addresses()->whereKeyNot($address->id)->update(['is_default' => false]);
            }

            if (isset($data['latitude'], $data['longitude'])) {
                $data['city_id'] = $this->cities->resolve((float) $data['latitude'], (float) $data['longitude'])?->id;
            }

            $address->fill($data)->save();
        });

        return ApiResponse::success(AddressResource::make($address->refresh()->load('city'))->resolve($request), __('messages.profile.address_saved'));
    }

    /**
     * Removes a place.
     */
    public function destroy(Request $request, Address $address): JsonResponse
    {
        Gate::authorize('delete', $address);

        DB::transaction(function () use ($address): void {
            $wasDefault = $address->is_default;
            $owner = $address->user;
            $address->delete();

            if ($wasDefault) {
                $owner->addresses()->orderBy('id')->first()?->update(['is_default' => true]);
            }
        });

        return ApiResponse::success(null, __('messages.profile.address_deleted'));
    }
}
