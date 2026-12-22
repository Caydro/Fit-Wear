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

    'deals' => [
        'sent' => 'Sent. We will tell you when they answer.',
        'countered' => 'Counter-offer sent.',
        'accepted' => 'Deal accepted. The items are reserved.',
        'declined' => 'Declined.',
        'cancelled' => 'Deal cancelled.',
        'scheduled' => 'Handover arranged.',
        'shipped' => 'Marked as shipped.',
        'received' => 'Thanks for confirming.',
        'own_item' => 'You cannot make a deal on your own item.',
        'phone_required' => 'Verify your phone number to make offers.',
        'item_unavailable' => 'This item is no longer available.',
        'already_open' => 'You already have an open deal on this item.',
        'kind_not_allowed' => 'This item does not accept that kind of deal.',
        'cannot_counter' => 'This deal cannot be countered.',
        'not_your_turn' => 'It is not your turn to answer.',
        'not_allowed_now' => 'That is not possible at this stage of the deal.',
        'amount_range' => 'The offer must be more than zero and not above the price.',
        'offer_items_count' => 'Offer between 1 and :max of your items.',
        'offer_items_invalid' => 'Some of those items are not yours or not available.',
        'top_up_payer_required' => 'Say who pays the top-up.',
        'delivery_unsupported' => 'The seller does not offer this delivery option.',
        'payment_required' => 'Choose how to pay.',
        'in_app_unavailable' => 'Paying in the app opens soon. Choose cash at meet-up for now.',
        'cash_not_allowed' => 'Cash is only possible at a meet-up the seller allows.',
    ],

    'chat' => [
        'own_item' => 'This is your own item.',
        'phone_required' => 'Verify your phone number to send messages.',
        'blocked' => 'You cannot contact this member.',
        'photo_preview' => 'Photo',
    ],

    'meeting' => [
        'changed' => 'This suggestion is no longer open.',
        'own_suggestion' => 'The other member has to accept your suggestion.',
        'pinned_point' => 'the point on the map',
        'push' => [
            'proposed' => 'Suggested meeting at :place',
            'accepted' => 'Agreed to meet at :place',
            'declined' => 'Declined meeting at :place',
            'withdrawn' => 'Withdrew the suggestion to meet at :place',
            'removed' => 'Removed the meeting place :place',
        ],
    ],

    'blocks' => [
        'self' => 'You cannot block yourself.',
        'blocked' => 'Member blocked. You will not see each other.',
        'unblocked' => 'Member unblocked.',
    ],

    'reviews' => [
        'thanks' => 'Thanks for your review.',
        'already' => 'You already reviewed this deal.',
        'not_allowed' => 'You can review a deal once it is completed.',
    ],

    'push' => [
        'someone' => 'Someone',
        'deal_offer_received' => ['title' => 'New offer', 'body' => ':name sent an offer for :item.'],
        'deal_countered' => ['title' => 'Counter-offer', 'body' => ':name replied to your offer for :item.'],
        'deal_accepted' => ['title' => 'Offer accepted', 'body' => ':name accepted the deal for :item.'],
        'deal_declined' => ['title' => 'Offer declined', 'body' => ':name declined the deal for :item.'],
        'deal_cancelled' => ['title' => 'Deal cancelled', 'body' => ':name cancelled the deal for :item.'],
        'deal_scheduled' => ['title' => 'Handover arranged', 'body' => ':name chose how to hand over :item.'],
        'deal_shipped' => ['title' => 'On its way', 'body' => ':item has been shipped.'],
        'deal_received' => ['title' => 'Item received', 'body' => ':name confirmed receiving their item.'],
        'deal_completed' => ['title' => 'Deal completed', 'body' => 'How did it go? Rate your deal for :item.'],
        'deal_expired' => ['title' => 'Offer expired', 'body' => 'The offer for :item expired without an answer.'],
        'deal_unavailable' => ['title' => 'Item no longer available', 'body' => ':item went to another deal.'],
        'deal_paid' => ['title' => 'Payment received', 'body' => 'The payment for :item is held safely until the buyer confirms.'],
        'deal_disputed' => ['title' => 'Dispute opened', 'body' => ':name opened a dispute on :item. The money stays held.'],
        'deal_dispute_withdrawn' => ['title' => 'Dispute withdrawn', 'body' => ':name withdrew the dispute on :item.'],
        'deal_dispute_resolved' => ['title' => 'Dispute decided', 'body' => 'Our team decided the dispute on :item.'],
        'saved_search' => [
            'title' => 'New for ":name"',
            'body' => '{1} 1 new item matches your search.|[2,*] :count new items match your search.',
        ],
    ],

    'payments' => [
        'not_payer' => 'Only the member who pays can open this checkout.',
        'already_paid' => 'This deal is already paid.',
        'gateway_down' => 'Payments are not available right now. Please try again shortly.',
        'not_refundable' => 'There is nothing to refund for this deal.',
        'refund_failed' => 'The refund could not be started. Please try again or contact support.',
        'return_title' => 'Payment received',
        'return_body' => 'You can go back to FitWear now.',
    ],

    'payouts' => [
        'below_minimum' => 'The minimum payout is :minimum (in piastres) and must be more than the fee.',
        'insufficient' => 'Your available balance is not enough for this payout.',
        'requested' => 'Payout requested. We will tell you when it is sent.',
        'invalid_transition' => 'This payout can no longer be changed.',
    ],

    'disputes' => [
        'opened' => 'Dispute opened. The money stays held until our team decides.',
        'withdrawn' => 'Dispute withdrawn.',
        'not_allowed' => 'You can open a dispute on a paid deal before it completes.',
        'split_amount' => 'The refund must be more than zero and less than the held amount.',
        'bad_outcome' => 'Unknown decision.',
    ],

    'reports' => [
        'thanks' => 'Thanks for telling us. Our team will look at it.',
        'self' => 'You cannot report yourself or your own content.',
    ],
];
