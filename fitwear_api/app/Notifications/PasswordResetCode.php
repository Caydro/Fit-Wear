<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/**
 * The email with the password code.
 */
class PasswordResetCode extends Notification
{
    use Queueable;

    public function __construct(private string $code, private int $minutes) {}

    /**
     * @return list<string>
     */
    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    /**
     * The email in the member's language.
     */
    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject(__('messages.password.mail_subject'))
            ->line(__('messages.password.mail_line', ['code' => $this->code, 'minutes' => $this->minutes]))
            ->line(__('messages.password.mail_ignore'));
    }
}
