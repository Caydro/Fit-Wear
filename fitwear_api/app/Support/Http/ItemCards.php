<?php

namespace App\Support\Http;

use App\Http\Resources\ItemCardResource;
use App\Models\Item;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;

/**
 * Turns a page of items into cards, with "is it in my favourites?" filled in using one
 * query for the whole page.
 */
class ItemCards
{
    /**
     * @param  Collection<int, Item>  $items
     * @return array<int, array<string, mixed>>
     */
    public static function present(Request $request, Collection $items): array
    {
        $items->loadMissing(['media', 'sizeValue', 'city']);
        $viewer = $request->user();
        $favorites = $viewer instanceof User && $items->isNotEmpty()
            ? $viewer->favoriteItems()->whereIn('items.id', $items->pluck('id'))->pluck('items.id')->flip()
            : collect();

        foreach ($items as $item) {
            $item->setAttribute('is_favorite', $viewer === null ? null : $favorites->has($item->id));
        }

        return ItemCardResource::collection($items)->resolve($request);
    }
}
