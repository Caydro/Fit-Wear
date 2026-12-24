<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\UploadAvatarRequest;
use App\Http\Resources\MeResource;
use App\Support\Http\ApiResponse;
use App\Support\Media\PhotoCleaner;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * A member's profile photo.
 */
class AvatarController extends Controller
{
    private const MAX_EDGE = 1024;

    /**
     * Re-encodes the photo before storing it: this strips EXIF data (including GPS location)
     * and caps the size.
     */
    public function store(UploadAvatarRequest $request): JsonResponse
    {
        $user = $request->user();
        PhotoCleaner::using($request->file('avatar'), self::MAX_EDGE, fn (string $path) => $user->addMedia($path)
            ->usingFileName('avatar.jpg')
            ->toMediaCollection('avatar'));

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.avatar_updated'));
    }

    /**
     * Removes the photo.
     */
    public function destroy(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->clearMediaCollection('avatar');

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.avatar_removed'));
    }
}
