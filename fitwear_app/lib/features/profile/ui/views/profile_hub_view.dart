import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/phone_number.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_credit.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S44: the Profile tab. Guests see a sign-in card; members see their account.
class ProfileHubView extends StatelessWidget {
  const ProfileHubView({required this.flavor, super.key});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<SessionViewModel>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: switch (session.status) {
        SessionStatus.unknown => const FwLoadingView(),
        SessionStatus.signedOut => _GuestBody(flavor: flavor),
        SessionStatus.signedIn => _MemberBody(user: session.user!, flavor: flavor),
      },
    );
  }
}

/// The profile page for someone who isn't signed in.
class _GuestBody extends StatelessWidget {
  const _GuestBody({required this.flavor});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: context.pagePadding(),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.primaryContainer,
            borderRadius: BorderRadius.circular(AppRadii.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.guestTitle, style: context.textStyles.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.guestBody, style: context.textStyles.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.signInOrJoin,
                  onPressed: () => const SignInRoute().push<void>(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _CommonSections(flavor: flavor),
        const AppCredit(),
      ],
    );
  }
}

/// The profile page of the signed-in member.
class _MemberBody extends StatelessWidget {
  const _MemberBody({required this.user, required this.flavor});

  final AppUser user;
  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return ListView(
      padding: context.pagePadding(),
      children: [
        Row(
          children: [
            Avatar(size: 72, url: user.avatarUrl, name: user.name),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name ?? l10n.unnamedMember, style: context.textStyles.headlineSmall),
                  if (user.city != null)
                    Text(
                      user.city!.name,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      if (user.isPhoneVerified)
                        _Badge(icon: Icons.verified_rounded, label: l10n.phoneVerifiedBadge),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!user.isPhoneVerified) ...[
          const SizedBox(height: AppSpacing.md),
          _Callout(
            title: l10n.verifyPhoneCalloutTitle,
            body: l10n.verifyPhoneCalloutBody,
            action: l10n.verifyPhoneAction,
            onTap: () => const VerifyPhoneRoute().push<void>(context),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          title: l10n.accountSection,
          children: [
            SectionTile(
              icon: Icons.checkroom_outlined,
              title: l10n.myListings,
              onTap: () => const MyListingsRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.walletTitle,
              onTap: () => const WalletRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.favorite_border_rounded,
              title: l10n.favorites,
              onTap: () => const FavoritesRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.bookmark_border_rounded,
              title: l10n.savedSearches,
              onTap: () => const SavedSearchesRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.edit_outlined,
              title: l10n.editProfile,
              onTap: () => const EditProfileRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.straighten_rounded,
              title: l10n.mySizes,
              subtitle: l10n.mySizesSubtitle,
              onTap: () => const MySizesRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.place_outlined,
              title: l10n.savedPlaces,
              onTap: () => const AddressesRoute().push<void>(context),
            ),
            SectionTile(
              icon: Icons.phone_iphone_rounded,
              title: l10n.phoneLabel,
              subtitle: user.phone == null ? l10n.notAdded : formatPhoneForDisplay(user.phone!),
              onTap: () => const VerifyPhoneRoute().push<void>(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _CommonSections(flavor: flavor),
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          children: [
            SectionTile(
              icon: Icons.logout_rounded,
              title: l10n.signOut,
              onTap: () => _confirmSignOut(context),
            ),
          ],
        ),
        const AppCredit(),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.signOut)),
        ],
      ),
    );
    if (confirmed ?? false) {
      if (!context.mounted) return;
      await context.read<SessionViewModel>().signOut();
    }
  }
}

/// Settings and legal pages, for guests and members alike.
class _CommonSections extends StatelessWidget {
  const _CommonSections({required this.flavor});

  final AppFlavor flavor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.moreSection,
      children: [
        SectionTile(
          icon: Icons.settings_outlined,
          title: l10n.settingsTitle,
          onTap: () => const SettingsRoute().push<void>(context),
        ),
        if (context.watch<SessionViewModel>().state.isSignedIn)
          SectionTile(
            icon: Icons.block_rounded,
            title: l10n.blockedMembers,
            onTap: () => const BlockedRoute().push<void>(context),
          ),
        SectionTile(
          icon: Icons.description_outlined,
          title: l10n.termsOfUse,
          onTap: () => const LegalRoute(slug: 'terms').push<void>(context),
        ),
        SectionTile(
          icon: Icons.privacy_tip_outlined,
          title: l10n.privacyPolicy,
          onTap: () => const LegalRoute(slug: 'privacy').push<void>(context),
        ),
        SectionTile(
          icon: Icons.block_rounded,
          title: l10n.prohibitedItems,
          onTap: () => const LegalRoute(slug: 'prohibited-items').push<void>(context),
        ),
        if (!flavor.isProduction)
          SectionTile(
            icon: Icons.palette_outlined,
            title: l10n.designGalleryOpen,
            onTap: () => const DesignGalleryRoute().push<void>(context),
          ),
      ],
    );
  }
}

/// A small mark such as "Phone verified".
class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = context.tokens.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.xxs),
        Text(label, style: context.textStyles.labelMedium?.copyWith(color: color)),
      ],
    );
  }
}

/// A reminder with a button, e.g. to verify the phone number.
class _Callout extends StatelessWidget {
  const _Callout({
    required this.title,
    required this.body,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String body;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline_rounded, color: context.colors.onSecondaryContainer),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(title, style: context.textStyles.titleMedium)),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(body, style: context.textStyles.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: action,
              expand: false,
              variant: AppButtonVariant.secondary,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}
