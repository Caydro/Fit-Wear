<?php

namespace App\Console\Commands;

use App\Enums\UserRole;
use App\Models\User;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;
use Illuminate\Support\Str;

/**
 * Creates (or promotes) a staff account for the admin panel and prints a one-time password.
 */
#[Signature('staff:create {email} {name} {--role=admin : admin or moderator}')]
#[Description('Create or promote an admin panel account')]
class CreateStaff extends Command
{
    /**
     * Creates the staff account, or makes an existing one staff, and prints a one-time password.
     */
    public function handle(): int
    {
        $role = UserRole::tryFrom((string) $this->option('role'));
        if ($role === null || ! $role->isStaff()) {
            $this->error('Role must be admin or moderator.');

            return self::INVALID;
        }

        $email = Str::lower((string) $this->argument('email'));
        $password = Str::password(20);
        $user = User::query()->firstOrNew(['email' => $email]);
        $user->forceFill([
            'name' => $user->name ?? (string) $this->argument('name'),
            'role' => $role,
            'password' => $password,
            'email_verified_at' => $user->email_verified_at ?? now(),
        ])->save();

        $this->info("{$role->value} ready: {$email}");
        $this->line("One-time password (change it after signing in): {$password}");

        return self::SUCCESS;
    }
}
