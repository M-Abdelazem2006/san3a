import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/feedback_helper.dart';
import '../../state/account_controller.dart';
import '../../state/theme_controller.dart';
import 'widgets/account_menu_tile.dart';
import 'widgets/account_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickLanguage(BuildContext context) {
    final AccountController controller = AccountController.instance;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final LanguageOption option in AccountController.languages)
              ListTile(
                title: Text(option.label),
                trailing: controller.locale.languageCode ==
                        option.locale.languageCode
                    ? Icon(
                        Icons.check,
                        color: Theme.of(sheetContext).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  controller.setLocale(option.locale);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Log out',
      message: 'Are you sure you want to log out?',
      confirmLabel: 'Log out',
    );
    if (!confirmed || !context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete account',
      message:
          'This will permanently delete your account. This action cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AccountController controller = AccountController.instance;
    final ThemeController themeController = ThemeController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListenableBuilder(
              listenable: Listenable.merge(
                <Listenable>[controller, themeController],
              ),
              builder: (BuildContext context, _) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: <Widget>[
                    AccountSection(
                      title: 'General',
                      children: <Widget>[
                        SwitchListTile(
                          title: const Text('Dark mode'),
                          subtitle: const Text('SAN3A emerald dark theme'),
                          value: themeController.isDark,
                          onChanged: (_) => themeController.toggle(),
                        ),
                        AccountMenuTile(
                          icon: Icons.language,
                          title: 'Language',
                          subtitle: controller.languageLabel,
                          onTap: () => _pickLanguage(context),
                        ),
                        AccountMenuTile(
                          icon: Icons.location_on_outlined,
                          title: 'Saved addresses',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.addresses),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AccountSection(
                      title: 'Notifications',
                      children: <Widget>[
                        SwitchListTile(
                          title: const Text('Push notifications'),
                          value: controller.pushEnabled,
                          onChanged: controller.setPushEnabled,
                        ),
                        SwitchListTile(
                          title: const Text('Booking updates'),
                          subtitle: const Text(
                            'Status changes and technician arrival',
                          ),
                          value: controller.bookingUpdates,
                          onChanged: controller.pushEnabled
                              ? controller.setBookingUpdates
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AccountSection(
                      title: 'About',
                      children: <Widget>[
                        AccountMenuTile(
                          icon: Icons.info_outline,
                          title: 'About SAN3A',
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'SAN3A',
                            applicationVersion: '1.0.0',
                            children: const <Widget>[
                              Text(
                                'On-demand home services with verified technicians.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AccountSection(
                      children: <Widget>[
                        AccountMenuTile(
                          icon: Icons.logout,
                          title: 'Log out',
                          onTap: () => _logout(context),
                        ),
                        AccountMenuTile(
                          icon: Icons.delete_forever_outlined,
                          title: 'Delete account',
                          destructive: true,
                          onTap: () => _deleteAccount(context),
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
