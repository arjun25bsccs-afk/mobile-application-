import 'package:material_ui/material_ui.dart';

import '../data/seed_entries.dart';
import '../models/company_size.dart';
import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _formKey = GlobalKey<FormState>();
  final _base = TextEditingController();
  final _bonus = TextEditingController(text: '0');
  final _equity = TextEditingController(text: '0');

  String _role = kRoles.first;
  String _city = kCities.first;
  String _band = experienceBands[1];
  CompanySize _companySize = CompanySize.midSize;
  String? _error;
  String? _successMessage;

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final profile = AppScope.of(context).profile;
    _role = profile.role;
    _city = profile.city;
    _band = profile.experienceBandLabel;
    _companySize = profile.companySize;
    _base.text = '${profile.baseSalary}';
    _bonus.text = '${profile.variableBonus}';
    _equity.text = '${profile.equityAnnual}';
  }

  @override
  void dispose() {
    _base.dispose();
    _bonus.dispose();
    _equity.dispose();
    super.dispose();
  }

  double? get _total {
    final b = double.tryParse(_base.text.trim());
    const zero = 0.0;
    final v = double.tryParse(_bonus.text.trim()) ?? zero;
    final e = double.tryParse(_equity.text.trim()) ?? zero;
    if (b == null || b <= 0 || v < 0 || e < 0) return null;
    return b + v + e;
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _successMessage = null;
    });
    if (!_formKey.currentState!.validate()) return;
    final total = _total;
    if (total == null) {
      setState(() => _error = 'Enter a positive base salary and non-negative bonus/equity.');
      return;
    }
    await AppScope.of(context).submitAnonymousCompensation(
      role: _role,
      city: _city,
      experienceYears: experienceBandFromLabel(_band),
      companySize: _companySize,
      baseSalary: double.parse(_base.text.trim()),
      variableBonus: double.tryParse(_bonus.text.trim()) ?? 0,
      equityAnnual: double.tryParse(_equity.text.trim()) ?? 0,
    );
    if (!mounted) return;
    setState(() {
      _successMessage =
          'Thank you! Your anonymous report (${Formatters.lpa(total)} total) is now included in local benchmarks.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.privacy_tip_outlined, size: 20, color: scheme.onPrimaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '100% anonymous: we never ask for your name, email, phone, company name or employee ID. Only role, city, experience band, company size and pay amounts are stored locally.',
                  style: TextStyle(fontSize: 12.5, color: scheme.onPrimaryContainer),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Form(
          key: _formKey,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Contribute your compensation',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Figures are annual amounts in INR Lakhs (₹L).',
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  _SelectField<String>(
                    label: 'Role',
                    value: _role,
                    items: kRoles,
                    onChanged: (v) => setState(() => _role = v!),
                  ),
                  const SizedBox(height: 12),
                  _SelectField<String>(
                    label: 'City',
                    value: _city,
                    items: kCities,
                    onChanged: (v) => setState(() => _city = v!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SelectField<String>(
                          label: 'Experience',
                          value: _band,
                          items: experienceBands,
                          onChanged: (v) => setState(() => _band = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SelectField<CompanySize>(
                          label: 'Company size',
                          value: _companySize,
                          items: CompanySize.values,
                          labelFor: (e) => e.shortLabel,
                          onChanged: (v) => setState(() => _companySize = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MoneyField(
                    label: 'Annual base salary (₹L)',
                    controller: _base,
                    onChanged: (_) => setState(() => _error = null),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter base salary greater than 0.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MoneyField(
                          label: 'Bonus (₹L)',
                          controller: _bonus,
                          onChanged: (_) => setState(() => _error = null),
                          validator: (v) {
                            final n = double.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) return 'Must be 0 or more.';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MoneyField(
                          label: 'Equity / yr (₹L)',
                          controller: _equity,
                          onChanged: (_) => setState(() => _error = null),
                          validator: (v) {
                            final n = double.tryParse(v?.trim() ?? '');
                            if (n == null || n < 0) return 'Must be 0 or more.';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Estimated total compensation',
                            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant)),
                        Text(total == null ? '—' : Formatters.lpaFull(total),
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800, color: scheme.primary)),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: AppColors.negative, fontSize: 12.5)),
                  ],
                  if (_successMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.positive.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.positive, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_successMessage!,
                                style: const TextStyle(
                                    fontSize: 12.5, color: AppColors.positive, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.lock_outline, size: 17),
                    label: const Text('Submit anonymously'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Your contribution updates benchmarks on this device immediately and can be removed any time from Settings.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _SelectField<T> extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelFor,
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T)? labelFor;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map((e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(
                      labelFor == null ? e.toString() : labelFor!(e),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }
}
