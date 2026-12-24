<?php

namespace App\Http\Controllers\Api\V1\Discovery;

use App\Http\Controllers\Controller;
use App\Http\Requests\Items\SearchItemsRequest;
use App\Models\SavedSearch;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Validation\ValidationException;

/**
 * Searches a member kept, with alerts for new items.
 */
class SavedSearchController extends Controller
{
    /**
     * All saved searches of this member.
     */
    public function index(Request $request): JsonResponse
    {
        return ApiResponse::success($request->user()->savedSearches()->latest('id')->get()->map($this->present(...))->values());
    }

    /**
     * Keeps a search, up to a limit.
     */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'min:1', 'max:80'],
            'alert_enabled' => ['sometimes', 'boolean'],
            'filters' => ['required', 'array'],
            ...SearchItemsRequest::nestedFilterRules('filters'),
        ]);

        if ($request->user()->savedSearches()->count() >= SavedSearch::MAX_PER_USER) {
            throw ValidationException::withMessages(['name' => __('messages.discovery.too_many_saved', ['max' => SavedSearch::MAX_PER_USER])]);
        }

        $search = $request->user()->savedSearches()->create([
            'name' => $data['name'],
            'alert_enabled' => $data['alert_enabled'] ?? true,
            'filters' => Arr::only($data['filters'], array_keys(SearchItemsRequest::filterRules())),
        ]);

        return ApiResponse::success($this->present($search), __('messages.discovery.search_saved'), 201);
    }

    /**
     * Renames it or switches its alerts on or off.
     */
    public function update(Request $request, SavedSearch $savedSearch): JsonResponse
    {
        abort_unless($savedSearch->user_id === $request->user()->id, 404);
        $data = $request->validate([
            'name' => ['sometimes', 'string', 'min:1', 'max:80'],
            'alert_enabled' => ['sometimes', 'boolean'],
        ]);
        $savedSearch->update($data);

        return ApiResponse::success($this->present($savedSearch), __('messages.discovery.search_updated'));
    }

    /**
     * Forgets a saved search.
     */
    public function destroy(Request $request, SavedSearch $savedSearch): JsonResponse
    {
        abort_unless($savedSearch->user_id === $request->user()->id, 404);
        $savedSearch->delete();

        return ApiResponse::success(null, __('messages.discovery.search_deleted'));
    }

    /**
     * @return array<string, mixed>
     */
    private function present(SavedSearch $search): array
    {
        return [
            'id' => $search->ulid,
            'name' => $search->name,
            'filters' => (object) $search->filters,
            'alert_enabled' => $search->alert_enabled,
            'created_at' => $search->created_at?->toIso8601String(),
        ];
    }
}
