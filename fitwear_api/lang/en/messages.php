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
        'social_unavailable' => 'This sign-in method is not available right now.',
        'social_invalid' => 'We could not verify this sign-in. Please try again.',
        'email_in_use' => 'An account with this email already exists. Sign in with your email and password.',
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

    'profile' => [
        'updated' => 'Profile updated.',
        'avatar_updated' => 'Profile photo updated.',
        'avatar_removed' => 'Profile photo removed.',
        'sizes_updated' => 'Your sizes are saved.',
        'address_saved' => 'Place saved.',
        'address_deleted' => 'Place deleted.',
        'too_many_addresses' => 'You can save up to :max places.',
        'phone_verified' => 'Your phone number is verified.',
    ],

    'legal' => [
        'accepted' => 'Thank you. Your acceptance is saved.',
        'outdated_version' => 'A newer version of this document is available. Please review it again.',
    ],

    'password' => [
        'code_sent' => 'If an account uses this email, we sent it a reset code.',
        'reset_done' => 'Your password has been changed.',
        'mail_subject' => 'Your FitWear password reset code',
        'mail_line' => 'Your code is :code. It expires in :minutes minutes.',
        'mail_ignore' => 'If you did not ask to reset your password, you can ignore this email.',
    ],

    'account' => [
        'deleted' => 'Your account has been deleted.',
        'export_requested' => 'We are preparing a copy of your data.',
    ],

    'listing' => [
        'draft_saved' => 'Draft saved.',
        'saved' => 'Listing saved.',
        'published' => 'Your item is live.',
        'deleted' => 'Listing deleted.',
        'photo_added' => 'Photo added.',
        'photo_removed' => 'Photo removed.',
        'too_many_photos' => 'You can add up to :max photos.',
        'photo_order_invalid' => 'The photo order does not match this listing.',
        'last_photo' => 'A live listing needs at least one photo.',
        'phone_required' => 'Verify your phone number before listing items.',
        'terms_required' => 'Please accept the terms of use before listing items.',
        'daily_limit' => 'You can publish up to :max items a day. Please try again tomorrow.',
        'status_not_allowed' => 'This listing cannot be changed now.',
        'photo_required' => 'Add at least one photo.',
        'title_required' => 'Add a title of 5 to 80 characters.',
        'category_required' => 'Choose a category and type.',
        'audience_required' => 'Choose who it is for.',
        'audience_mismatch' => 'This type is not available for the chosen audience.',
        'condition_required' => 'Choose the condition.',
        'size_required' => 'Choose a size.',
        'size_mismatch' => 'This size does not fit the chosen type.',
        'deal_type_required' => 'Choose exchange, sell, or both.',
        'price_required' => 'Add a price.',
        'location_required' => 'Choose where the item is.',
        'delivery_required' => 'Choose meet-up, shipping, or both.',
        'shipping_payer_required' => 'Choose who pays for shipping.',
    ],

    'discovery' => [
        'bad_cursor' => 'This page link has expired. Please refresh.',
        'not_available' => 'This item is no longer available.',
        'own_item' => 'You cannot save your own item.',
        'saved' => 'Saved to favourites.',
        'removed' => 'Removed from favourites.',
        'too_many_saved' => 'You can save up to :max searches.',
        'search_saved' => 'Search saved. We will tell you about new matches.',
        'search_updated' => 'Search updated.',
        'search_deleted' => 'Search deleted.',
    ],
];
