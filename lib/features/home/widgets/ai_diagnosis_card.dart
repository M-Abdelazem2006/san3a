import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

class AiDiagnosisCard extends StatelessWidget {
  const AiDiagnosisCard({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      color: colors.primaryContainer,
      child: ListTile(
        onTap: onStart,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        contentPadding: const EdgeInsets.all(AppSpacing.md),
        textColor: colors.onPrimaryContainer,
        iconColor: colors.onPrimaryContainer,
        leading: const Icon(Icons.auto_awesome),
        title: Text('AI diagnosis', style: theme.textTheme.titleMedium),
        subtitle: const Text(
          'Describe the problem to get a technician type and estimated cost.',
        ),
        trailing: const Icon(Icons.arrow_forward),
      ),
    );
  }
}
