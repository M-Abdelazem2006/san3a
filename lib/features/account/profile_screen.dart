import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/account_models.dart';
import '../../state/account_controller.dart';
import 'widgets/account_menu_tile.dart';
import 'widgets/account_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountController controller = AccountController.instance;
    final NavigatorState navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, _) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: <Widget>[
                    _ProfileHeader(profile: controller.profile),
                    const SizedBox(height: AppSpacing.xl),
                    AccountSection(
                      title: 'My account',
                      children: <Widget>[
                        AccountMenuTile(
                          icon: Icons.person_outline,
                          title: 'Edit profile',
                          onTap: () =>
                              navigator.pushNamed(AppRoutes.editProfile),
                        ),
                        AccountMenuTile(
                          icon: Icons.favorite_border,
                          title: 'Saved providers',
                          subtitle: '${controller.savedProviders.length} saved',
                          onTap: () =>
                              navigator.pushNamed(AppRoutes.savedProviders),
                        ),
                        AccountMenuTile(
                          icon: Icons.location_on_outlined,
                          title: 'Saved addresses',
                          subtitle: '${controller.addresses.length} saved',
                          onTap: () => navigator.pushNamed(AppRoutes.addresses),
                        ),
                        AccountMenuTile(
                          icon: Icons.settings_outlined,
                          title: 'Settings',
                          onTap: () => navigator.pushNamed(AppRoutes.settings),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: <Widget>[
            CircleAvatar(
              radius: AppSizes.avatarLg / 2,
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              child: Text(
                profile.initials,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              profile.fullName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              profile.role,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _InfoRow(icon: Icons.phone_outlined, text: profile.phone),
            const SizedBox(height: AppSpacing.xs),
            _InfoRow(icon: Icons.email_outlined, text: profile.email),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.onPrimaryContainer;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: AppSizes.iconSm, color: color),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
