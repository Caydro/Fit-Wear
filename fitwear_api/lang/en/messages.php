<?php

return [
    'ok' => 'OK',
    'validation_failed' => 'Please check the highlighted fields.',
    'unauthenticated' => 'Please sign in to continue.',
    'forbidden' => 'You are not allowed to do this.',
    'not_found' => 'We could not find what you were looking for.',
    'too_many_requests' => 'Too many requests. Please wait a moment and try again.',
    'request_failed' => 'The request could not be completed.',
    'server_error' => 'Something went wrong on our side. Please try again later.',

    'auth' => [
        'signed_in' => 'Signed in successfully.',
        'registered' => 'Your account has been created.',
        'signed_out' => 'Signed out.',
        'signed_out_everywhere' => 'Signed out from all devices.',
        'refreshed' => 'Session refreshed.',
        'refresh_invalid' => 'Your session has expired. Please sign in again.',
        'account_blocked' => 'This account is suspended. Please contact support.',
    ],

    'otp' => [
        'sent' => 'We sent a verification code to your phone.',
        'sms' => 'Your FitWear code is :code. It expires in :minutes minutes. Never share it with anyone.',
        'invalid' => 'The code is incorrect.',
        'expired' => 'The code has expired. Please request a new one.',
        'too_many_attempts' => 'Too many wrong attempts. Please request a new code.',
        'wait' => 'Please wait :seconds seconds before requesting another code.',
    ],

    'idempotency' => [
        'missing' => 'An Idempotency-Key header is required for this request.',
        'invalid' => 'The Idempotency-Key header is invalid.',
        'in_progress' => 'This request is already being processed.',
        'reused' => 'This Idempotency-Key was already used for a different request.',
    ],
];
