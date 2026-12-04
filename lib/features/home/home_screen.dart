import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/state_view.dart';
import '../../data/models/booking.dart';
import '../../data/models/category_selection.dart';
import '../../data/models/home_data.dart';
import '../../data/models/offer.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/home_repository.dart';
import '../../state/bookings_controller.dart';
import '../../state/home_controller.dart';
import '../../state/theme_controller.dart';
import 'widgets/ai_diagnosis_card.dart';
import 'widgets/booking_status_card.dart';
import 'widgets/category_grid.dart';
import 'widgets/home_header.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/offer_list.dart';
import 'widgets/technician_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final HomeRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller = HomeController(widget.repository);
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    _controller.clearFilters();
  }

  void _openTechnician(Technician technician) {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(
      context,
      AppRoutes.technicianDetails,
      arguments: technician,
    );
  }

  void _openSearch() {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, AppRoutes.search);
  }

  void _openNotifications() {
    Navigator.pushNamed(context, AppRoutes.notifications);
  }

  void _openAiDiagnosis() {
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, AppRoutes.createRequest);
  }

  void _openActiveBooking(HomeBookingSummary summary) {
    final Booking? full = BookingsController.instance.findById(summary.bookingId);
    if (full != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.bookingDetails,
        arguments: full,
      );
    } else {
      showMessage(context, summary.status);
    }
  }

  Future<void> _openCategories() async {
    FocusScope.of(context).unfocus();
    final CategorySelection? selection =
        await Navigator.pushNamed<CategorySelection>(
      context,
      AppRoutes.categories,
      arguments: _controller.categoryId,
    );
    if (!mounted || selection == null) return;
    _controller.selectCategory(selection.categoryId);
  }

  void _handleOffer(Offer offer) {
    if (offer.categoryId != null) {
      _controller.selectCategory(offer.categoryId);
      showMessage(context, '${offer.title} — filtered technicians below');
    } else {
      showMessage(context, offer.title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        final HomeData? data = _controller.data;
        final Widget child = switch (_controller.status) {
          HomeStatus.loading => const SafeArea(child: HomeSkeleton()),
          HomeStatus.ready when data != null => _buildContent(data),
          _ => StateView(
              icon: Icons.cloud_off,
              title: 'Something went wrong',
              message: 'We could not load the home page.',
              actionLabel: 'Try again',
              onAction: _controller.load,
            ),
        };
        return AnimatedSwitcher(
          duration: AppDurations.normal,
          child: child,
        );
      },
    );
  }

  Widget _buildContent(HomeData data) {
    final List<Technician> technicians = _controller.visibleTechnicians;
    final HomeBookingSummary? booking = data.activeBooking;

    return RefreshIndicator(
      onRefresh: _controller.load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: <Widget>[
          HomeHeader(
            location: data.location,
            searchController: _search,
            onSearch: _controller.search,
            onToggleTheme: ThemeController.instance.toggle,
            onNotifications: _openNotifications,
            onOpenSearch: _openSearch,
          ),
          _Section(
            child: AiDiagnosisCard(onStart: _openAiDiagnosis),
          ),
          if (booking != null)
            _Section(
              child: BookingStatusCard(
                booking: booking,
                onTap: () => _openActiveBooking(booking),
              ),
            ),
          _Section(
            child: SectionHeader(
              title: 'Services',
              actionLabel: 'See all',
              onAction: _openCategories,
            ),
          ),
          _Section(
            child: CategoryGrid(
              categories: data.categories,
              selectedId: _controller.categoryId,
              onSelected: _controller.toggleCategory,
            ),
          ),
          const _Section(child: SectionHeader(title: 'Offers')),
          const SizedBox(height: AppSpacing.sm),
          _Constrained(
            child: OfferList(
              offers: data.offers,
              onSelected: _handleOffer,
            ),
          ),
          _Section(
            child: SectionHeader(
              title: 'Technicians near you',
              actionLabel: _controller.hasFilters ? 'Clear filters' : null,
              onAction: _clearFilters,
            ),
          ),
          _Section(
            child: technicians.isEmpty
                ? StateView(
                    icon: Icons.search_off,
                    title: 'No technicians found',
                    message: 'Try another name or service.',
                    actionLabel: 'Show all',
                    onAction: _clearFilters,
                  )
                : TechnicianList(
                    technicians: technicians,
                    onSelected: _openTechnician,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _Constrained(
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            0,
          ),
          child: child,
        ),
      ),
    );
  }
}
