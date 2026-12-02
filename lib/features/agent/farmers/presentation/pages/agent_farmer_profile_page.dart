import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';

import '../../models/agent_farmer.dart';
import '../providers/agent_farmer_provider.dart';

class AgentFarmerProfilePage extends ConsumerStatefulWidget {
  final AgentFarmer farmer;

  const AgentFarmerProfilePage({super.key, required this.farmer});

  @override
  ConsumerState<AgentFarmerProfilePage> createState() =>
      _AgentFarmerProfilePageState();
}

class _AgentFarmerProfilePageState
    extends ConsumerState<AgentFarmerProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.farmer.fullName);
  late final _phone = TextEditingController(text: widget.farmer.phoneNumber);
  late final _location = TextEditingController(text: widget.farmer.location);
  late final _farm = TextEditingController(text: widget.farmer.farmName);
  late final _size = TextEditingController(
    text: widget.farmer.farmSizeHectares,
  );
  late final _crops = TextEditingController(
    text: widget.farmer.crops.join(', '),
  );
  late final _livestock = TextEditingController(
    text: widget.farmer.livestock.join(', '),
  );
  bool _saving = false;
  bool _farmerConfirmed = false;
  late String _supportStatus = widget.farmer.supportStatus;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _location.dispose();
    _farm.dispose();
    _size.dispose();
    _crops.dispose();
    _livestock.dispose();
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Please enter this information.'
      : null;

  List<String> _splitList(String text) => text
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final updated = widget.farmer.copyWith(
      fullName: _name.text.trim(),
      phoneNumber: _phone.text.trim(),
      location: _location.text.trim(),
      farmName: _farm.text.trim(),
      farmSizeHectares: _size.text.trim(),
      crops: _splitList(_crops.text),
      livestock: _splitList(_livestock.text),
      supportStatus: _supportStatus,
      consentRecordedAt: DateTime.now(),
    );
    try {
      await ref.read(agentFarmersProvider.notifier).update(updated);
      if (!mounted) return;
      Navigator.pop(context, updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Farmer and farm details updated.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update details: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AgentColors.background,
    appBar: AppBar(title: const Text('Farmer and farm details')),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Keep this farmer’s information current',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Update these details while working with the farmer.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            _field(_name, 'Farmer name', Icons.person_outline, required: true),
            _field(
              _phone,
              'Phone number',
              Icons.phone_outlined,
              keyboard: TextInputType.phone,
              required: true,
            ),
            _field(
              _location,
              'Village or location',
              Icons.place_outlined,
              required: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Farm profile',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _field(_farm, 'Farm name', Icons.agriculture_outlined),
            _field(
              _size,
              'Farm size (hectares)',
              Icons.square_foot_outlined,
              keyboard: const TextInputType.numberWithOptions(decimal: true),
            ),
            _field(
              _crops,
              'Crops grown',
              Icons.grass_outlined,
              hint: 'Separate items with commas',
            ),
            _field(
              _livestock,
              'Livestock',
              Icons.pets_outlined,
              hint: 'Separate items with commas',
            ),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              initialValue: _supportStatus,
              decoration: const InputDecoration(
                labelText: 'Support status',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(
                  value: 'Needs follow-up',
                  child: Text('Needs follow-up'),
                ),
                DropdownMenuItem(
                  value: 'Awaiting farmer',
                  child: Text('Awaiting farmer'),
                ),
              ],
              onChanged: _saving
                  ? null
                  : (value) =>
                        setState(() => _supportStatus = value ?? 'Active'),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _farmerConfirmed,
              onChanged: _saving
                  ? null
                  : (value) =>
                        setState(() => _farmerConfirmed = value ?? false),
              title: const Text('Farmer confirmed these details'),
              subtitle: const Text(
                'Record their approval before saving the profile changes.',
              ),
            ),
            FilledButton.icon(
              onPressed: _saving || !_farmerConfirmed ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving…' : 'Save details'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? hint,
    TextInputType keyboard = TextInputType.text,
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
      validator: required ? _required : null,
    ),
  );
}
