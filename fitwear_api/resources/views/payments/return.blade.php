<!DOCTYPE html>
<html lang="{{ app()->getLocale() }}" dir="{{ app()->getLocale() === 'ar' ? 'rtl' : 'ltr' }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FitWear</title>
    <style>
        body { font-family: system-ui, sans-serif; display: grid; place-items: center; min-height: 100vh; margin: 0; background: #FBF6EF; color: #2B1B1D; }
        main { text-align: center; padding: 24px; max-width: 420px; }
    </style>
</head>
<body>
<main>
    <h1>{{ __('messages.payments.return_title') }}</h1>
    <p>{{ __('messages.payments.return_body') }}</p>
</main>
</body>
</html>
