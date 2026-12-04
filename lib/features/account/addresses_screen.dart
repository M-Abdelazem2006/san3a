import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/ux_states.dart';
import '../../data/models/account_models.dart';
import '../../state/account_controller.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  IconData _iconFor(String label) {
    switch (label) {
      case 'Home':
        return Icons.home_outlined;
      case 'Work':
        return Icons.work_outline;
      default:
        return Icons.place_outlined;
    }
  }

  Future<void> _add(BuildContext context) async {
    final SavedAddress? address = await showModalBottomSheet<SavedAddress>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddAddressSheet(),
    );
    if (address != null) AccountController.instance.addAddress(address);
  }

  @override
  Widget build(BuildContext context) {
    final AccountController controller = AccountController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Add address'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, _) {
                final List<SavedAddress> addresses = controller.addresses;
                if (addresses.isEmpty) {
                  return const AppEmptyWidget(
                    icon: Icons.location_off_outlined,
                    title: 'No saved addresses',
                    subtitle: 'Add your home or work address to book faster.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSizes.listBottomInset,
                  ),
                  itemCount: addresses.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) {
                    final SavedAddress a = addresses[index];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: Icon(_iconFor(a.label)),
                        title: Text(a.label),
                        subtitle: Text('${a.addressLine}\n${a.area}, ${a.city}'),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Delete address',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => controller.removeAddress(a.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _line = TextEditingController();
  final TextEditingController _area = TextEditingController();
  final TextEditingController _city = TextEditingController();
  String _label = 'Home';

  @override
  void dispose() {
    _line.dispose();
    _area.dispose();
    _city.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      SavedAddress(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: _label,
        addressLine: _line.text.trim(),
        area: _area.text.trim(),
        city: _city.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'New address',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedButton<String>(
                segments: const <ButtonSegment<String>>[
                  ButtonSegment<String>(value: 'Home', label: Text('Home')),
                  ButtonSegment<String>(value: 'Work', label: Text('Work')),
                  ButtonSegment<String>(value: 'Other', label: Text('Other')),
                ],
                selected: <String>{_label},
                onSelectionChanged: (Set<String> s) =>
                    setState(() => _label = s.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _line,
                label: 'Address',
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _area,
                label: 'Area / neighborhood',
                textInputAction: TextInputAction.next,
                validator: _required,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _city,
                label: 'City',
                textInputAction: TextInputAction.done,
                validator: _required,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Save address',
                icon: Icons.save_outlined,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
