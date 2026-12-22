<?php

namespace App\Http\Controllers\Api\V1\Safety;

use App\Enums\ReportReason;
use App\Enums\ReportTarget;
use App\Http\Controllers\Controller;
use App\Services\Admin\ReportService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ReportController extends Controller
{
    public function store(Request $request, ReportService $reports): JsonResponse
    {
        $data = $request->validate([
            'target_type' => ['required', Rule::enum(ReportTarget::class)],
            'target_id' => ['required', 'string', 'size:26'],
            'reason' => ['required', Rule::enum(ReportReason::class)],
            'details' => ['nullable', 'string', 'max:1000'],
        ]);

        $report = $reports->create(
            $request->user(),
            ReportTarget::from($data['target_type']),
            $data['target_id'],
            ReportReason::from($data['reason']),
            $data['details'] ?? null,
        );

        return ApiResponse::success(['id' => $report->ulid], __('messages.reports.thanks'), 201);
    }
}
