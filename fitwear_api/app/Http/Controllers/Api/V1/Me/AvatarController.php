<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Http\Controllers\Controller;
use App\Http\Requests\Me\UploadAvatarRequest;
use App\Http\Resources\MeResource;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Spatie\Image\Image;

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
        $cleanPath = tempnam(sys_get_temp_dir(), 'avatar').'.jpg';

        try {
            Image::load($request->file('avatar')->getRealPath())
                ->width(self::MAX_EDGE)
                ->height(self::MAX_EDGE)
                ->format('jpg')
                ->save($cleanPath);

            $user->addMedia($cleanPath)
                ->usingFileName('avatar.jpg')
                ->toMediaCollection('avatar');
        } finally {
            if (is_file($cleanPath)) {
                @unlink($cleanPath);
            }
        }

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.avatar_updated'));
    }

    public function destroy(Request $request): JsonResponse
    {
        $user = $request->user();
        $user->clearMediaCollection('avatar');

        return ApiResponse::success(MeResource::make($user->refresh())->resolve($request), __('messages.profile.avatar_removed'));
    }
}
