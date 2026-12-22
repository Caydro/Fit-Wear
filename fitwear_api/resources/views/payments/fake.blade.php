<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Test checkout</title>
    <style>
        body { font-family: system-ui, sans-serif; display: grid; place-items: center; min-height: 100vh; margin: 0; background: #F4F4F4; }
        main { background: #fff; padding: 24px; border-radius: 16px; max-width: 360px; width: 100%; text-align: center; }
        form { margin-top: 12px; }
        button { width: 100%; padding: 14px; border-radius: 12px; border: 0; font-size: 16px; cursor: pointer; }
        .pay { background: #1B7F4B; color: #fff; }
        .decline { background: #EEE; color: #333; }
    </style>
</head>
<body>
<main>
    <p><strong>Test checkout</strong>: no real money moves.</p>
    <p>{{ number_format($payment->total_minor / 100, 2) }} {{ $payment->currency }}</p>
    <form method="POST" action="{{ $payUrl }}"><button class="pay" type="submit">Pay</button></form>
    <form method="POST" action="{{ $declineUrl }}"><button class="decline" type="submit">Decline</button></form>
</main>
</body>
</html>
