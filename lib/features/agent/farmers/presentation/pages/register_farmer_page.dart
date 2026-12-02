import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mobile_app/core/constants/app_colors.dart';
import 'package:mobile_app/features/agent/theme/agent_colors.dart';
import 'package:mobile_app/features/authentication/data/auth_provider.dart';
import 'package:mobile_app/features/agent/farmers/models/agent_farmer.dart';
import '../providers/agent_farmer_provider.dart';

class RegisterFarmerPage extends ConsumerStatefulWidget {
  const RegisterFarmerPage({super.key});

  @override
  ConsumerState<RegisterFarmerPage> createState() => _RegisterFarmerPageState();
}

class _RegisterFarmerPageState extends ConsumerState<RegisterFarmerPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _farmController = TextEditingController();
  final _farmSizeController = TextEditingController();
  final _cropsController = TextEditingController();
  final _livestockController = TextEditingController();
  bool _consentGiven = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _farmController.dispose();
    _farmSizeController.dispose();
    _cropsController.dispose();
    _livestockController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Record the farmer’s consent to continue.'),
        ),
      );
      return;
    }

    final agent = ref.read(currentUserProvider);
    if (agent == null || !agent.role.isAgent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in with an agent demo account.')),
      );
      return;
    }

    setState(() => _saving = true);
    final now = DateTime.now();
    final farmer = AgentFarmer(
      id: 'FAR-${now.microsecondsSinceEpoch}',
      agentId: agent.id,
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      location: _locationController.text.trim(),
      farmName: _farmController.text.trim(),
      farmSizeHectares: _farmSizeController.text.trim(),
      crops: _splitList(_cropsController.text),
      livestock: _splitList(_livestockController.text),
      registeredAt: now,
      consentRecordedAt: now,
    );

    try {
      await ref.read(agentFarmersProvider.notifier).register(farmer);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  List<String> _splitList(String text) => text
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AgentColors.background,
      appBar: AppBar(title: const Text('Register farmer')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Farmer details',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter these details with the farmer’s permission. The assigned agent is recorded with the registration.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Farmer full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: _required,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final requiredError = _required(value);
                  if (requiredError != null) return requiredError;
                  if (value!.trim().length < 9) {
                    return 'Enter a valid phone number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Village, town or region',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: _required,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _farmController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Farm name (optional)',
                  prefixIcon: Icon(Icons.agriculture_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _farmSizeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Farm size in hectares (optional)',
                  prefixIcon: Icon(Icons.square_foot_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cropsController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Crops grown (optional)',
                  hintText: 'Separate items with commas',
                  prefixIcon: Icon(Icons.grass_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _livestockController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Livestock (optional)',
                  hintText: 'Separate items with commas',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _consentGiven,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _consentGiven = value ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'Farmer gave permission for this registration',
                ),
                subtitle: const Text(
                  'The agent and consent date are saved with the demo record.',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add_alt_1),
                  label: Text(_saving ? 'Saving…' : 'Save farmer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
