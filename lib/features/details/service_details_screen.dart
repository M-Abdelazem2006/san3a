import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../data/models/service_item.dart';
import 'widgets/detail_widgets.dart';

class ServiceDetailsScreen extends StatelessWidget {
  const ServiceDetailsScreen({super.key, required this.service});

  final HomeService service;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return DetailsPage(
      title: 'Service details',
      children: <Widget>[
        Material(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 150,
            child: Icon(
              service.icon,
              size: 72,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(service.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 14),
        DetailSection(
          title: 'About this service',
          children: <Widget>[Text(service.description)],
        ),
        DetailSection(
          title: 'Estimated cost',
          children: <Widget>[
            Text(
              service.estimate,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Illustrative estimate only. Final pricing is confirmed after inspection when required.',
            ),
          ],
        ),
        const DetailSection(
          title: 'How it works',
          children: <Widget>[
            DetailLine(label: '1. Describe the issue', value: 'AI + Photo'),
            DetailLine(label: '2. Technician matched', value: 'By location'),
            DetailLine(label: '3. Confirm price', value: 'After inspection'),
          ],
        ),
      ],
      action: FilledButton(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.createRequest,
          arguments: service,
        ),
        child: const Text('Request service'),
      ),
    );
  }
}
