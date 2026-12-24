<?php

namespace App\Support\Media;

use Illuminate\Http\UploadedFile;
use Spatie\Image\Enums\ImageDriver;
use Spatie\Image\Image;

/**
 * Turns an uploaded photo into a fresh JPEG before it is stored. Phones write the GPS position
 * into photos; drawing the picture again leaves that (and anything hidden in the file) behind.
 */
class PhotoCleaner
{
    /**
     * Hands the path of a clean copy to [$store] and removes that copy afterwards.
     *
     * @template T
     *
     * @param  callable(string): T  $store
     * @return T
     */
    public static function using(UploadedFile $photo, int $maxEdge, callable $store): mixed
    {
        $cleanPath = tempnam(sys_get_temp_dir(), 'photo').'.jpg';

        try {
            // GD on purpose. Left to choose, the library takes Imagick where it is installed (most
            // Linux servers), and Imagick copies the GPS position into the new file.
            Image::useImageDriver(ImageDriver::Gd)
                ->loadFile($photo->getRealPath())
                ->width($maxEdge)
                ->height($maxEdge)
                ->format('jpg')
                ->save($cleanPath);

            return $store($cleanPath);
        } finally {
            foreach ([$cleanPath, substr($cleanPath, 0, -4)] as $temporary) {
                if (is_file($temporary)) {
                    @unlink($temporary);
                }
            }
        }
    }
}
