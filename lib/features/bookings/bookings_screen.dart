import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/ux_states.dart';
import '../../data/models/booking.dart';
import '../../state/bookings_controller.dart';

enum _BookingFilter { all, active, completed }

/// Full Bookings tab replacing the old "Coming Soon" placeholder.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  _BookingFilter _filter = _BookingFilter.all;

  @override
  Widget build(BuildContext context) {
    final BookingsController controller = BookingsController.instance;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.createRequest),
        icon: const Icon(Icons.auto_awesome),
        label: const Text('New Request'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, _) {
                final List<Booking> items = controller.bookings.where((Booking b) {
                  return switch (_filter) {
                    _BookingFilter.all => true,
                    _BookingFilter.active => !b.isCompleted,
                    _BookingFilter.completed => b.isCompleted,
                  };
                }).toList();

                return Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: <Widget>[
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == _BookingFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _BookingFilter.all),
                          ),
                          ChoiceChip(
                            label: const Text('Active'),
                            selected: _filter == _BookingFilter.active,
                            onSelected: (_) =>
                                setState(() => _filter = _BookingFilter.active),
                          ),
                          ChoiceChip(
                            label: const Text('Completed'),
                            selected: _filter == _BookingFilter.completed,
                            onSelected: (_) => setState(
                              () => _filter = _BookingFilter.completed,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: items.isEmpty
                          ? AppEmptyWidget(
                              title: 'No bookings here',
                              subtitle:
                                  'Start an AI diagnosis to request a verified craftsman.',
                              icon: Icons.event_note_outlined,
                              actionLabel: 'Request service',
                              onAction: () => Navigator.pushNamed(
                                context,
                                AppRoutes.createRequest,
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.sm,
                                AppSpacing.lg,
                                AppSizes.listBottomInset,
                              ),
                              itemCount: items.length,
                              itemBuilder: (BuildContext context, int index) {
                                final Booking booking = items[index];
                                return AnimatedListItem(
                                  index: index,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: Card(
                                      child: ListTile(
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.bookingDetails,
                                          arguments: booking,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.all(AppSpacing.md),
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              theme.colorScheme.primaryContainer,
                                          child: Icon(
                                            booking.service.icon,
                                            color: theme
                                                .colorScheme.onPrimaryContainer,
                                          ),
                                        ),
                                        title: Text(
                                          '${booking.service.name} (#${booking.id})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            const SizedBox(height: AppSpacing.xs),
                                            Text(
                                              '${booking.status} • ${booking.provider ?? 'Assigning'}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: AppSpacing.sm),
                                            LinearProgressIndicator(
                                              value: booking.progress,
                                              borderRadius: AppRadius.smAll,
                                            ),
                                          ],
                                        ),
                                        trailing: const Icon(Icons.chevron_right),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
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
