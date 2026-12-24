<?php

namespace App\Services\Chat;

/**
 * Hides phone numbers, emails and links in chat until a deal is accepted,
 * so first contact stays in the app where it is safer.
 */
class ContactMasker
{
    public const MASK = '•••';

    /** Seven or more digits, allowing spaces, dots, dashes and a leading +; Western and Arabic-Indic digits. */
    private const PHONE = '/\+?[0-9\x{0660}-\x{0669}\x{06F0}-\x{06F9}](?:[\s.\-()]*[0-9\x{0660}-\x{0669}\x{06F0}-\x{06F9}]){6,}/u';

    private const EMAIL = '/[A-Z0-9._%+\-]+@[A-Z0-9.\-]+\.[A-Z]{2,}/iu';

    private const URL = '/\b(?:https?:\/\/|www\.)\S+|\b[a-z0-9\-]+\.(?:com|net|org|me|io|co|eg|app|link|ly|gl|to)(?:\/\S*)?/iu';

    /**
     * Replaces emails, links and phone numbers with dots.
     */
    public function mask(string $text): string
    {
        foreach ([self::EMAIL, self::URL, self::PHONE] as $pattern) {
            $text = (string) preg_replace($pattern, self::MASK, $text);
        }

        return $text;
    }

    /**
     * Whether there is anything to hide.
     */
    public function containsContact(string $text): bool
    {
        return $this->mask($text) !== $text;
    }
}
