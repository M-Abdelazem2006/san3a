import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/widgets/app_button.dart';
import '../../data/models/booking.dart';
import '../../state/bookings_controller.dart';
import 'widgets/detail_widgets.dart';

class BookingDetailsScreen extends StatefulWidget {
  const BookingDetailsScreen({super.key, required this.booking});

  final Booking booking;

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late Booking _booking;

  @override
  void initState() {
    super.initState();
    _booking = BookingsController.instance.findById(widget.booking.id) ??
        widget.booking;
  }

  Future<void> _openReport() async {
    final QuoteDecision? decision =
        await Navigator.pushNamed<QuoteDecision>(
      context,
      AppRoutes.inspectionReport,
      arguments: _booking,
    );
    if (!mounted || decision == null) return;
    setState(() => _booking = _booking.withDecision(decision));
    BookingsController.instance.saveBooking(_booking);
    showMessage(context, _booking.status);
  }

  Future<void> _rateBooking() async {
    int selectedStars = 5;
    final int? stars = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setDialogState) => AlertDialog(
          title: const Text('Rate completed service'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('How was your experience with ${_booking.provider ?? 'the technician'}?'),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(5, (int i) {
                  final int star = i + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => selectedStars = star),
                    icon: Icon(
                      star <= selectedStars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: AppSizes.iconLg,
                    ),
                  );
                }),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selectedStars),
              child: const Text('Submit review'),
            ),
          ],
        ),
      ),
    );
    if (stars == null || !mounted) return;
    setState(() => _booking = _booking.withRating(stars));
    BookingsController.instance.saveBooking(_booking);
    showMessage(context, 'Thank you! Submitted $stars★ verified review.');
  }

  @override
  Widget build(BuildContext context) {
    Widget? action;
    if (_booking.report != null &&
        _booking.decision == QuoteDecision.pending) {
      action = AppButton(
        label: 'View inspection report',
        icon: Icons.assignment_outlined,
        onPressed: _openReport,
      );
    } else if (_booking.decision == QuoteDecision.approved &&
        _booking.userRating == null) {
      action = AppButton(
        label: 'Complete & rate technician',
        icon: Icons.star_outline,
        onPressed: _rateBooking,
      );
    }

    return DetailsPage(
      title: 'Booking details',
      action: action,
      children: <Widget>[
        Text(
          _booking.service.name,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text('Booking #${_booking.id}'),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(_booking.status),
        ),
        const SizedBox(height: AppSpacing.lg),
        DetailSection(
          title: 'Request information',
          children: <Widget>[
            DetailLine(
              label: 'Address',
              value: _booking.address,
              icon: Icons.location_on_outlined,
            ),
            DetailLine(
              label: 'Schedule',
              value: _booking.schedule,
              icon: Icons.calendar_today_outlined,
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            Text(_booking.description),
          ],
        ),
        DetailSection(
          title: 'Assigned technician',
          children: <Widget>[
            DetailLine(
              label: 'Technician',
              value: _booking.provider ?? 'Not assigned yet',
              icon: Icons.person_outline,
            ),
            const Text('Matched via SAN3A location-based dispatching.'),
          ],
        ),
        DetailSection(
          title: 'Pricing',
          children: <Widget>[
            DetailLine(
              label: 'Estimated cost',
              value: _booking.service.estimate,
            ),
            if (_booking.report != null)
              DetailLine(
                label: 'Final quote',
                value: '${_booking.report!.total} EGP',
              )
            else
              const Text('Inspection report is not available yet.'),
            if (_booking.userRating != null)
              DetailLine(
                label: 'Your verified rating',
                value: '${_booking.userRating} / 5 ★',
                icon: Icons.verified_outlined,
              ),
          ],
        ),
      ],
    );
  }
}
