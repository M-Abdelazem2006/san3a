import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/widgets/app_cards.dart';
import '../../data/models/account_models.dart';
import '../../data/models/chat_models.dart';
import '../../data/models/service_item.dart';
import '../../data/models/technician.dart';
import '../../state/account_controller.dart';
import '../../state/bookings_controller.dart';
import '../../state/chat_controller.dart';
import '../home/widgets/technician_avatar.dart';
import 'widgets/detail_widgets.dart';

class TechnicianDetailsScreen extends StatelessWidget {
  const TechnicianDetailsScreen({super.key, required this.technician});

  final Technician technician;

  void _toggleFavorite(BuildContext context) {
    final AccountController account = AccountController.instance;
    final bool wasSaved = account.isSaved(technician.id);
    account.toggleSaved(
      SavedProvider(
        id: technician.id,
        name: technician.name,
        specialty: technician.profession,
        area: technician.area,
        rating: technician.rating,
        completedJobs: technician.completedJobs,
        isAvailable: technician.isAvailable,
      ),
    );
    showMessage(
      context,
      wasSaved
          ? '${technician.name} removed from saved'
          : '${technician.name} saved to favorites',
    );
  }

  void _openChat(BuildContext context) {
    final ChatThread thread = ChatController.instance.openOrCreateThread(
      technicianId: technician.id,
      technicianName: technician.name,
      profession: technician.profession,
    );
    Navigator.pushNamed(context, AppRoutes.chatRoom, arguments: thread);
  }

  /// The catalog service that matches this technician's trade.
  HomeService get _service {
    return BookingsController.instance.services.firstWhere(
      (HomeService s) => s.categoryId == technician.categoryId,
      orElse: () => BookingsController.instance.services.first,
    );
  }

  void _requestInspection(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.createRequest,
      arguments: <String, Object?>{
        'service': _service,
        'provider': technician.name,
      },
    );
  }

  void _openServiceDetails(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.serviceDetails,
      arguments: _service,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AccountController account = AccountController.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(technician.profession),
        actions: <Widget>[
          ListenableBuilder(
            listenable: account,
            builder: (BuildContext context, _) {
              final bool saved = account.isSaved(technician.id);
              return IconButton(
                tooltip: saved ? 'Remove favorite' : 'Save technician',
                onPressed: () => _toggleFavorite(context),
                icon: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  color: saved ? AppColors.error : null,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: <Widget>[
                Center(
                  child: TechnicianAvatar(
                    technician: technician,
                    size: AppSizes.avatarLg,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        technician.name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    if (technician.isVerified) ...<Widget>[
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(
                        Icons.verified,
                        color: AppColors.info,
                        size: AppSizes.iconMd,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${technician.profession} • ${technician.area}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                DetailSection(
                  title: 'Overview',
                  children: <Widget>[
                    Text(technician.bio),
                    const SizedBox(height: AppSpacing.md),
                    DetailLine(
                      label: 'Rating',
                      value:
                          '★ ${technician.rating} (${technician.reviewCount} reviews)',
                      icon: Icons.star_outline,
                    ),
                    DetailLine(
                      label: 'Completed jobs',
                      value: '${technician.completedJobs}',
                      icon: Icons.task_alt,
                    ),
                    DetailLine(
                      label: 'Distance',
                      value: '${technician.distanceKm} km away',
                      icon: Icons.location_on_outlined,
                    ),
                    DetailLine(
                      label: 'Inspection fee',
                      value: '${technician.inspectionFee} EGP',
                      icon: Icons.payments_outlined,
                    ),
                  ],
                ),
                AppCard(
                  onTap: () => _openServiceDetails(context),
                  child: Row(
                    children: <Widget>[
                      Icon(_service.icon, color: theme.colorScheme.primary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _service.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'Estimated ${_service.estimate}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openChat(context),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('Message'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: technician.isAvailable
                            ? () => _requestInspection(context)
                            : null,
                        child: Text(
                          technician.isAvailable
                              ? 'Request inspection'
                              : 'Currently busy',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
