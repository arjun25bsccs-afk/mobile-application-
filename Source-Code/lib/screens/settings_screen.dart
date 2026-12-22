import 'package:material_ui/material_ui.dart';

import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final submissions = controller.userSubmissions;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined, size: 18, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text('Appearance',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  RadioGroup<String>(
                    groupValue: controller.themeMode,
                    onChanged: (v) => controller.setThemeMode(v!),
                    child: Column(
                      children: const <Widget>[
                        RadioListTile<String>(
                          value: 'system',
                          title: Text('System default'),
                          dense: true,
                        ),
                        RadioListTile<String>(
                          value: 'light',
                          title: Text('Light'),
                          dense: true,
                        ),
                        RadioListTile<String>(
                          value: 'dark',
                          title: Text('Dark'),
                          dense: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_off_outlined, size: 18, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text('My anonymous submissions',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text('${submissions.length}',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w800, color: scheme.primary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (submissions.isEmpty)
                    Text(
                      'You have not contributed any compensation reports on this device yet.',
                      style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                    )
                  else
                    ...submissions.reversed.map((entry) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(entry.role,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${entry.city} · ${entry.experienceBandLabel} · ${entry.companySize.shortLabel} · ${Formatters.lpa(entry.totalCompensation)}',
                              style: const TextStyle(fontSize: 11.5)),
                          trailing: IconButton(
                            tooltip: 'Delete submission',
                            icon: const Icon(Icons.delete_outline, size: 20),
                            color: AppColors.negative,
                            onPressed: () => _confirmDelete(context, controller, entry.id),
                          ),
                        )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 18, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text('Offline-first & private',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All data is stored locally on this device using shared_preferences. There is no login, server, analytics tracking, or employer identification. '
                    'The built-in sample dataset provides initial benchmarks and is clearly labeled in the app.',
                    style: TextStyle(fontSize: 12.5, height: 1.5, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => _confirmReset(context, controller),
                    icon: const Icon(Icons.restart_alt_rounded, size: 17),
                    label: const Text('Reset profile, submissions & checklist'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.negative),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Career Specific Applications · v1.0.0',
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppController controller,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete submission?'),
        content: const Text('This anonymous report will be removed from your local benchmarks.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) await controller.deleteSubmission(id);
  }

  Future<void> _confirmReset(BuildContext context, AppController controller) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all local data?'),
        content: const Text(
            'This restores the default profile, clears your anonymous submissions and resets the negotiation checklist and theme.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed == true) await controller.resetAllData();
  }
}
