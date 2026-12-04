import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/state_view.dart';
import '../../core/widgets/ux_states.dart';
import '../../data/models/category_selection.dart';
import '../../data/models/home_data.dart';
import '../../data/models/service_category.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/home_repository.dart';
import '../home/widgets/category_tile.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.repository,
    this.selectedCategoryId,
  });

  final HomeRepository repository;
  final String? selectedCategoryId;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<HomeData> _future = widget.repository.fetchHome();

  void _retry() {
    setState(() => _future = widget.repository.fetchHome());
  }

  void _select(String id) {
    final String? next = id == widget.selectedCategoryId ? null : id;
    Navigator.pop(context, CategorySelection(next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All services'),
        actions: <Widget>[
          if (widget.selectedCategoryId != null)
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, const CategorySelection(null)),
              child: const Text('Clear filter'),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: FutureBuilder<HomeData>(
              future: _future,
              builder:
                  (BuildContext context, AsyncSnapshot<HomeData> snapshot) {
                final HomeData? data = snapshot.data;
                if (snapshot.hasError) {
                  return StateView(
                    icon: Icons.cloud_off,
                    title: 'Something went wrong',
                    message: 'We could not load the services.',
                    actionLabel: 'Try again',
                    onAction: _retry,
                  );
                }
                if (data == null) {
                  return const AppLoadingWidget(
                    message: 'Loading services...',
                  );
                }
                return _buildGrid(data);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(HomeData data) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double tileHeight =
        scaler.scale(AppSizes.categoryTileHeight) + AppSpacing.lg;
    final double captionHeight =
        scaler.scale(AppSizes.iconSm) + AppSpacing.xs;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: <Widget>[
        Text('Choose a service', style: text.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Technicians on Home are filtered by the service you pick.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: data.categories.length,
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: AppSizes.categoryTileWidth * 1.5,
            mainAxisExtent: tileHeight + AppSpacing.xs + captionHeight,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
          ),
          itemBuilder: (BuildContext context, int index) {
            final ServiceCategory category = data.categories[index];
            final int count = _countFor(data.technicians, category.id);
            return Column(
              key: ValueKey<String>(category.id),
              children: <Widget>[
                SizedBox(
                  height: tileHeight,
                  width: double.infinity,
                  child: CategoryTile(
                    category: category,
                    isSelected: category.id == widget.selectedCategoryId,
                    onTap: () => _select(category.id),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  count == 1 ? '1 technician' : '$count technicians',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  int _countFor(List<Technician> technicians, String categoryId) =>
      technicians.where((Technician t) => t.categoryId == categoryId).length;
}
