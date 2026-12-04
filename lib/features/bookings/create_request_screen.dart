import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/feedback_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_cards.dart';
import '../../core/widgets/app_text_field.dart';
import '../../data/models/account_models.dart';
import '../../data/models/booking.dart';
import '../../data/models/service_item.dart';
import '../../state/account_controller.dart';
import '../../state/bookings_controller.dart';

/// AI Diagnosis Assistant & Create Service Request screen (Phase 1 core flow).
class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({
    super.key,
    this.initialService,
    this.initialProvider,
  });

  final HomeService? initialService;
  final String? initialProvider;

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _description = TextEditingController();
  late final TextEditingController _address;

  late HomeService _selectedService;
  bool _needsInspection = true;
  bool _hasPhoto = false;
  bool _aiAnalyzed = false;
  String _schedule = 'Tomorrow, 11:00 AM';

  static const List<String> _schedules = <String>[
    'Today, 04:00 PM',
    'Tomorrow, 11:00 AM',
    'Tomorrow, 06:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    final List<HomeService> services = BookingsController.instance.services;
    _selectedService = widget.initialService ?? services.first;
    final List<SavedAddress> saved = AccountController.instance.addresses;
    _address = TextEditingController(
      text: saved.isNotEmpty
          ? '${saved.first.addressLine}, ${saved.first.city}'
          : '12 El Tayaran St, Nasr City, Cairo',
    );
  }

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  void _runAiDiagnosis() {
    final String text = _description.text.toLowerCase();
    final List<HomeService> all = BookingsController.instance.services;
    HomeService matched = _selectedService;

    if (text.contains('leak') || text.contains('pipe') || text.contains('sink')) {
      matched = all.firstWhere((HomeService s) => s.id == 'plumbing',
          orElse: () => matched);
    } else if (text.contains('wire') ||
        text.contains('socket') ||
        text.contains('light') ||
        text.contains('electric')) {
      matched = all.firstWhere((HomeService s) => s.id == 'electricity',
          orElse: () => matched);
    } else if (text.contains('ac') ||
        text.contains('cool') ||
        text.contains('air')) {
      matched = all.firstWhere((HomeService s) => s.id == 'ac',
          orElse: () => matched);
    } else if (text.contains('door') ||
        text.contains('wood') ||
        text.contains('cabinet')) {
      matched = all.firstWhere((HomeService s) => s.id == 'carpentry',
          orElse: () => matched);
    }

    setState(() {
      _selectedService = matched;
      _aiAnalyzed = true;
    });
    showMessage(
      context,
      'AI suggested ${matched.name} (${matched.estimate})',
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final Booking created = BookingsController.instance.createRequest(
      service: _selectedService,
      address: _address.text.trim(),
      description: _description.text.trim(),
      schedule: _schedule,
      provider: widget.initialProvider,
      needsInspection: _needsInspection,
    );
    showMessage(context, 'Request #${created.id} submitted!');
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.bookingDetails,
      arguments: created,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<HomeService> services = BookingsController.instance.services;

    return Scaffold(
      appBar: AppBar(title: const Text('AI Diagnosis & Request')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    DropdownButtonFormField<HomeService>(
                      initialValue: _selectedService,
                      decoration: const InputDecoration(
                        labelText: 'Service category',
                        prefixIcon: Icon(Icons.build_circle_outlined),
                      ),
                      items: services
                          .map(
                            (HomeService s) => DropdownMenuItem<HomeService>(
                              value: s,
                              child: Text(s.name),
                            ),
                          )
                          .toList(),
                      onChanged: (HomeService? value) {
                        if (value != null) {
                          setState(() => _selectedService = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Describe your problem',
                      hint:
                          'e.g. Water leaking under the kitchen sink pipe...',
                      controller: _description,
                      maxLines: 3,
                      validator: Validators.requiredField,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _hasPhoto = !_hasPhoto);
                              showMessage(
                                context,
                                _hasPhoto
                                    ? 'Issue photo attached (demo)'
                                    : 'Photo removed',
                              );
                            },
                            icon: Icon(
                              _hasPhoto
                                  ? Icons.check_circle_outline
                                  : Icons.add_a_photo_outlined,
                            ),
                            label: Text(_hasPhoto ? 'Photo added' : 'Add photo'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: _runAiDiagnosis,
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Run AI Check'),
                          ),
                        ),
                      ],
                    ),
                    if (_aiAnalyzed) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        color: theme.colorScheme.primaryContainer,
                        borderColor: theme.colorScheme.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.auto_awesome,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'AI Preliminary Diagnosis',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Recommended Specialist: ${_selectedService.name}',
                            ),
                            Text(
                              'Estimated Cost (±15%): ${_selectedService.estimate}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Request on-site technical inspection'),
                      subtitle: const Text(
                        'Technician inspects first and sends an exact quote before work starts.',
                      ),
                      value: _needsInspection,
                      onChanged: (bool v) =>
                          setState(() => _needsInspection = v),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: 'Service address',
                      controller: _address,
                      prefixIcon: Icons.location_on_outlined,
                      validator: Validators.requiredField,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: _schedule,
                      decoration: const InputDecoration(
                        labelText: 'Preferred time slot',
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      items: _schedules
                          .map(
                            (String s) => DropdownMenuItem<String>(
                              value: s,
                              child: Text(s),
                            ),
                          )
                          .toList(),
                      onChanged: (String? v) {
                        if (v != null) setState(() => _schedule = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: 'Submit Request',
                      icon: Icons.send_rounded,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
