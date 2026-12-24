<?php

namespace App\Models;

use App\Enums\UserRole;
use App\Enums\UserStatus;
use Database\Factories\UserFactory;
use Filament\Models\Contracts\FilamentUser;
use Filament\Models\Contracts\HasName;
use Filament\Panel;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Laravel\Sanctum\HasApiTokens;
use Spatie\Image\Enums\Fit;
use Spatie\MediaLibrary\HasMedia;
use Spatie\MediaLibrary\InteractsWithMedia;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

/**
 * A member or staff account.
 */
#[Fillable(['name', 'email', 'phone_e164', 'password', 'locale'])]
#[Hidden(['id', 'password', 'remember_token'])]
class User extends Authenticatable implements FilamentUser, HasMedia, HasName
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, InteractsWithMedia, Notifiable, SoftDeletes;

    /**
     * Defaults mirror the column defaults so a freshly created model is complete without a refresh.
     *
     * @var array<string, mixed>
     */
    protected $attributes = [
        'status' => 'active',
        'role' => 'member',
        'locale' => 'ar',
    ];

    protected static function booted(): void
    {
        static::creating(function (User $user): void {
            $user->ulid ??= (string) Str::ulid();
        });
    }

    /**
     * Public routes and the app address users by ULID, never by the sequential id.
     */
    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return HasMany<RefreshToken, $this>
     */
    public function refreshTokens(): HasMany
    {
        return $this->hasMany(RefreshToken::class);
    }

    /**
     * @return HasOne<UserProfile, $this>
     */
    public function profile(): HasOne
    {
        return $this->hasOne(UserProfile::class);
    }

    /**
     * Only staff who can sign in open the admin panel.
     */
    public function canAccessPanel(Panel $panel): bool
    {
        return $this->role->isStaff() && $this->status->canAuthenticate() && $this->password !== null;
    }

    /**
     * The name shown in the admin panel.
     */
    public function getFilamentName(): string
    {
        return $this->name ?? $this->email ?? 'Staff';
    }

    /**
     * Admins may also handle money and staff.
     */
    public function isAdmin(): bool
    {
        return $this->role === UserRole::Admin;
    }

    /**
     * The profile, created on first use.
     */
    public function ensureProfile(): UserProfile
    {
        return $this->profile ?? $this->profile()->create();
    }

    /**
     * @return HasMany<UserSize, $this>
     */
    public function sizes(): HasMany
    {
        return $this->hasMany(UserSize::class);
    }

    /**
     * @return HasMany<Item, $this>
     */
    public function items(): HasMany
    {
        return $this->hasMany(Item::class);
    }

    /**
     * Members this member blocked.
     *
     * @return BelongsToMany<User, $this>
     */
    public function blockedUsers(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'user_blocks', 'blocker_id', 'blocked_id')->withPivot('created_at');
    }

    /**
     * True when either member blocked the other: they can't see each other's items or talk.
     */
    public function isBlockedWith(User $other): bool
    {
        return DB::table('user_blocks')
            ->where(fn ($q) => $q->where('blocker_id', $this->id)->where('blocked_id', $other->id))
            ->orWhere(fn ($q) => $q->where('blocker_id', $other->id)->where('blocked_id', $this->id))
            ->exists();
    }

    /**
     * Ids of members on either side of a block with this member.
     *
     * @return list<int>
     */
    public function blockedEitherWayIds(): array
    {
        return DB::table('user_blocks')->where('blocker_id', $this->id)->pluck('blocked_id')
            ->merge(DB::table('user_blocks')->where('blocked_id', $this->id)->pluck('blocker_id'))
            ->unique()->values()->all();
    }

    /**
     * @return HasMany<DeviceToken, $this>
     */
    public function deviceTokens(): HasMany
    {
        return $this->hasMany(DeviceToken::class);
    }

    /**
     * Push tokens for the notification channel.
     *
     * @return list<string>
     */
    public function routeNotificationForPush(): array
    {
        return $this->deviceTokens()->pluck('token')->all();
    }

    /**
     * Private realtime channel for this member.
     */
    public function receivesBroadcastNotificationsOn(): string
    {
        return 'users.'.$this->ulid;
    }

    /**
     * @return BelongsToMany<Item, $this>
     */
    public function favoriteItems(): BelongsToMany
    {
        return $this->belongsToMany(Item::class, 'favorites')->withPivot('created_at');
    }

    /**
     * @return HasMany<SavedSearch, $this>
     */
    public function savedSearches(): HasMany
    {
        return $this->hasMany(SavedSearch::class);
    }

    /**
     * @return HasMany<Address, $this>
     */
    public function addresses(): HasMany
    {
        return $this->hasMany(Address::class);
    }

    /**
     * @return HasMany<SocialAccount, $this>
     */
    public function socialAccounts(): HasMany
    {
        return $this->hasMany(SocialAccount::class);
    }

    /**
     * @return HasMany<UserConsent, $this>
     */
    public function consents(): HasMany
    {
        return $this->hasMany(UserConsent::class);
    }

    /**
     * One profile photo at a time.
     */
    public function registerMediaCollections(): void
    {
        $this->addMediaCollection('avatar')
            ->singleFile()
            ->acceptsMimeTypes(['image/jpeg', 'image/png', 'image/webp']);
    }

    /**
     * A small square copy of the photo.
     */
    public function registerMediaConversions(?Media $media = null): void
    {
        $this->addMediaConversion('thumb')
            ->fit(Fit::Crop, 256, 256)
            ->format('webp')
            ->nonQueued();
    }

    /**
     * The small profile photo, if there is one.
     */
    public function avatarUrl(): ?string
    {
        $media = $this->getFirstMedia('avatar');

        return $media?->getUrl('thumb');
    }

    /**
     * Whether the phone number was confirmed with a code.
     */
    public function isPhoneVerified(): bool
    {
        return $this->phone_verified_at !== null;
    }

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'phone_verified_at' => 'datetime',
            'id_verified_at' => 'datetime',
            'last_seen_at' => 'datetime',
            'password' => 'hashed',
            'status' => UserStatus::class,
            'role' => UserRole::class,
        ];
    }
}
