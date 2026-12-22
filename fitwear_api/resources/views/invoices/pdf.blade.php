<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>{{ $invoice->number }}</title>
    <style>
        body { font-family: DejaVu Sans, sans-serif; font-size: 12px; color: #2B1B1D; }
        h1 { font-size: 20px; margin: 0 0 4px; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th, td { padding: 8px; border-bottom: 1px solid #DDD; text-align: left; }
        td.amount, th.amount { text-align: right; }
        .muted { color: #6B5B5D; }
        .total td { font-weight: bold; border-bottom: 0; }
    </style>
</head>
<body>
    @php
        $money = fn (int $minor) => number_format($minor / 100, 2).' '.$invoice->currency;
        $labels = [
            'item' => 'Item price',
            'top_up' => 'Exchange top-up',
            'buyer_protection' => 'Buyer protection fee',
            'commission' => 'FitWear commission',
        ];
        $titles = [
            'receipt' => 'Payment receipt',
            'commission_invoice' => 'Tax invoice: commission',
            'payout_statement' => 'Payout statement',
        ];
    @endphp
    <h1>FitWear</h1>
    <div class="muted">Clothes Exchange</div>
    <h2>{{ $titles[$invoice->type->value] ?? 'Invoice' }}</h2>
    <p>
        Number: <strong>{{ $invoice->number }}</strong><br>
        Date: {{ $invoice->issued_at->format('Y-m-d H:i') }}<br>
        Issued to: {{ $invoice->user?->name ?? 'FitWear member' }}
    </p>
    <table>
        <thead>
        <tr><th>Description</th><th class="amount">Amount</th><th class="amount">VAT</th></tr>
        </thead>
        <tbody>
        @foreach ($invoice->lines as $line)
            <tr>
                <td>{{ $labels[$line['label']] ?? $line['label'] }}</td>
                <td class="amount">{{ $money($line['amount_minor']) }}</td>
                <td class="amount">{{ $money($line['vat_minor'] ?? 0) }}</td>
            </tr>
        @endforeach
        <tr class="total"><td>Subtotal</td><td class="amount">{{ $money($invoice->subtotal_minor) }}</td><td></td></tr>
        <tr class="total"><td>VAT</td><td class="amount">{{ $money($invoice->vat_minor) }}</td><td></td></tr>
        <tr class="total"><td>Total</td><td class="amount">{{ $money($invoice->total_minor) }}</td><td></td></tr>
        </tbody>
    </table>
</body>
</html>
