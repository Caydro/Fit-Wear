<x-filament-panels::page>
    @php
        $fees = $this->getFees();
        $run = $this->getLastRun();
    @endphp

    <x-filament::section heading="Fees in force">
        <dl style="display:grid;grid-template-columns:1fr auto;gap:6px 24px;">
            @foreach ($fees as $key => $value)
                <dt>{{ $key }}</dt><dd style="text-align:end;font-variant-numeric:tabular-nums;">{{ $value }}</dd>
            @endforeach
        </dl>
        <p style="margin-top:8px;opacity:.7;">Rates are basis points (100 = 1%); amounts are piastres (100 = 1 EGP).</p>
    </x-filament::section>

    <x-filament::section heading="In-app payments">
        {{ $this->getPaymentsEnabled() ? 'On: members can pay in the app (escrow).' : 'Off: members arrange cash at meet-ups only.' }}
    </x-filament::section>

    <x-filament::section heading="Last reconciliation">
        @if ($run === null)
            Not run yet.
        @else
            <p>{{ $run->created_at->format('Y-m-d H:i') }}: <strong>{{ $run->status === 'ok' ? 'books agree' : count($run->issues).' difference(s)' }}</strong></p>
            @foreach ($run->issues as $issue)
                <pre style="white-space:pre-wrap;">{{ json_encode($issue) }}</pre>
            @endforeach
        @endif
    </x-filament::section>
</x-filament-panels::page>
