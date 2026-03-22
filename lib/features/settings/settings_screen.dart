// UI_SPEC.md Settings Screen — 5 sections: Profile, Appearance, Notifications,
// Tasks, Data. Full implementation.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neu_decoration.dart';
import '../../core/database/isar_service.dart';
import '../../providers/theme_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/task_provider.dart';
import '../../shared/neu_toggle.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  AppColorTokens _tokens(BuildContext context) =>
      Theme.of(context).extension<AppColorTokens>()!;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = _tokens(context);
    final settings = ref.watch(settingsProvider);
    final themeVariant = ref.watch(themeProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings',
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Syne',
                )),
            const SizedBox(height: 24),

            // ── Profile ───────────────────────────────────────────────
            _Section('Profile', tokens, [
              _SettingRow(
                label: 'Display Name',
                value:
                    settings.userName.isEmpty ? 'Not set' : settings.userName,
                tokens: tokens,
                onTap: () => _editName(context, ref, settings),
              ),
            ]),
            const SizedBox(height: 16),

            // ── Appearance ────────────────────────────────────────────
            _Section('Appearance', tokens, [
              _SettingRow(
                label: 'App Theme',
                value: themeVariant.name.substring(0, 1).toUpperCase() +
                    themeVariant.name.substring(1),
                tokens: tokens,
                onTap: () => _pickTheme(context, ref, themeVariant, tokens),
              ),
              _SettingRow(
                label: 'Font Size',
                value: settings.fontSize.substring(0, 1).toUpperCase() +
                    settings.fontSize.substring(1),
                tokens: tokens,
                onTap: () => _pickFontSize(context, ref, settings, tokens),
              ),
              _ToggleRow(
                label: 'Animations',
                value: settings.animationsEnabled,
                tokens: tokens,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setAnimationsEnabled(v),
              ),
            ]),
            const SizedBox(height: 16),

            // ── Notifications ─────────────────────────────────────────
            _Section('Notifications', tokens, [
              _ToggleRow(
                label: 'Task Reminders',
                value: settings.taskRemindersEnabled,
                tokens: tokens,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .setTaskRemindersEnabled(v),
              ),
              _ToggleRow(
                label: 'Streak Alerts (8PM)',
                value: settings.streakAlertsEnabled,
                tokens: tokens,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .setStreakAlertsEnabled(v),
              ),
              _ToggleRow(
                label: 'Daily Digest (9PM)',
                value: settings.dailyDigestEnabled,
                tokens: tokens,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .setDailyDigestEnabled(v),
              ),
            ]),
            const SizedBox(height: 16),

            // ── Tasks ─────────────────────────────────────────────────
            _Section('Tasks', tokens, [
              _ToggleRow(
                label: 'Smart Sort',
                value: settings.smartSortEnabled,
                tokens: tokens,
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setSmartSortEnabled(v),
              ),
              _SettingRow(
                label: 'Default Repeat',
                value: settings.defaultRepeat.substring(0, 1).toUpperCase() +
                    settings.defaultRepeat.substring(1),
                tokens: tokens,
                onTap: () => _pickRepeat(context, ref, settings, tokens),
              ),
            ]),
            const SizedBox(height: 16),

            // ── Data ──────────────────────────────────────────────────
            _Section('Data', tokens, [
              _SettingRow(
                label: 'Export Data',
                value: 'JSON',
                tokens: tokens,
                onTap: () => _exportData(context, ref, tokens),
              ),
              _SettingRow(
                label: 'Import Data',
                value: 'JSON',
                tokens: tokens,
                onTap: () => _importData(context, ref, tokens),
              ),
              _SettingRow(
                label: 'View Archive',
                tokens: tokens,
                onTap: () => SettingsScreen.showArchive(context, ref, tokens),
              ),
              _SettingRow(
                label: 'Reset All Data',
                isDestructive: true,
                tokens: tokens,
                onTap: () => _confirmReset(context, ref, tokens),
              ),
            ]),
            const SizedBox(height: 40),

            // App version
            Center(
              child: Text(
                'Seyal  v1.0.0',
                style: TextStyle(color: tokens.textMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editName(
      BuildContext context, WidgetRef ref, AppSettings settings) async {
    final tokens = _tokens(context);
    final ctrl = TextEditingController(text: settings.userName);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Display Name',
            style: TextStyle(
                color: tokens.textPrimary, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          style: TextStyle(color: tokens.textPrimary),
          decoration: InputDecoration(
            hintText: 'Your name',
            hintStyle: TextStyle(color: tokens.textMuted),
            border: InputBorder.none,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text('Cancel', style: TextStyle(color: tokens.textMuted))),
          TextButton(
              onPressed: () => Navigator.of(context).pop(ctrl.text.trim()),
              child: Text('Save',
                  style: TextStyle(
                      color: tokens.textPrimary, fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (result != null) {
      ref.read(settingsProvider.notifier).setUserName(result);
    }
  }

  void _pickFontSize(BuildContext context, WidgetRef ref, AppSettings settings,
      AppColorTokens tokens) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['small', 'medium', 'large']
              .map((size) => ListTile(
                    title: Text(
                        size.substring(0, 1).toUpperCase() + size.substring(1),
                        style: TextStyle(color: tokens.textPrimary)),
                    trailing: settings.fontSize == size
                        ? Icon(Icons.check, color: tokens.textPrimary)
                        : null,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setFontSize(size);
                      Navigator.of(context).pop();
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _pickTheme(BuildContext context, WidgetRef ref, AppThemeVariant current,
      AppColorTokens tokens) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppThemeVariant.values
              .map((v) => ListTile(
                    title: Text(
                        v.name.substring(0, 1).toUpperCase() +
                            v.name.substring(1),
                        style: TextStyle(color: tokens.textPrimary)),
                    trailing: current == v
                        ? Icon(Icons.check, color: tokens.textPrimary)
                        : null,
                    onTap: () {
                      ref.read(themeProvider.notifier).setTheme(v);
                      Navigator.of(context).pop();
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _pickRepeat(BuildContext context, WidgetRef ref, AppSettings settings,
      AppColorTokens tokens) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['once', 'daily', 'weekdays']
              .map((r) => ListTile(
                    title: Text(
                        r.substring(0, 1).toUpperCase() + r.substring(1),
                        style: TextStyle(color: tokens.textPrimary)),
                    trailing: settings.defaultRepeat == r
                        ? Icon(Icons.check, color: tokens.textPrimary)
                        : null,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setDefaultRepeat(r);
                      Navigator.of(context).pop();
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  static Future<void> showArchive(
      BuildContext context, WidgetRef ref, AppColorTokens tokens) async {
    final tasks = await ref.read(archivedTasksProvider.future);
    if (!context.mounted) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Archive',
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  )),
            ),
            if (tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Your archive is empty.',
                    style: TextStyle(color: tokens.textMuted)),
              )
            else
              Expanded(
                child: ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.only(bottom: 32),
                  itemCount: tasks.length,
                  itemBuilder: (_, i) {
                    final t = tasks[i];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: neuDecoration(
                            tokens: tokens, style: NeuStyle.raised, radius: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(t.taskName,
                                  style: TextStyle(color: tokens.textPrimary)),
                            ),
                            TextButton(
                              onPressed: () async {
                                final restored = t.copyWith(isArchived: false);
                                await ref
                                    .read(taskMutationProvider.notifier)
                                    .saveTask(restored);
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                              child: Text('Restore',
                                  style: TextStyle(
                                      color: tokens.textPrimary, fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(
      BuildContext context, WidgetRef ref, AppColorTokens tokens) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset All Data',
            style: TextStyle(
                color: tokens.errorTextColor, fontWeight: FontWeight.w700)),
        content: Text(
          'This will permanently delete ALL tasks, labels, and streaks. This cannot be undone.',
          style: TextStyle(color: tokens.textMuted),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: tokens.textMuted))),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Delete Everything',
                  style: TextStyle(
                      color: tokens.errorTextColor,
                      fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (confirmed != true) return;

    await IsarService.instance.clearAllData();
    await ref.read(settingsProvider.notifier).resetToDefaults();
    ref.invalidate(taskListProvider);
    ref.invalidate(labelsProvider);
    ref.invalidate(archivedTasksProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('All data has been reset.',
            style: TextStyle(color: tokens.textPrimary)),
        backgroundColor: tokens.surface,
        duration: const Duration(seconds: 3),
      ));
    }
  }

  Future<void> _exportData(
      BuildContext context, WidgetRef ref, AppColorTokens tokens) async {
    try {
      final jsonStr = await IsarService.instance.exportData();

      String downloadPath;
      if (Platform.isAndroid) {
        // Direct write to public Downloads
        downloadPath = '/storage/emulated/0/Download';
      } else {
        final dir = await getDownloadsDirectory();
        downloadPath = dir?.path ?? '';
      }

      if (downloadPath.isEmpty) {
        throw Exception('Could not find downloads directory');
      }

      final dateStr =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final file = File('$downloadPath/seyal_export_$dateStr.json');
      await file.writeAsString(jsonStr);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Data exported to Downloads folder.',
              style: TextStyle(color: tokens.textPrimary)),
          backgroundColor: tokens.surface,
          duration: const Duration(seconds: 3),
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('ERR-012: Export failed. $e',
              style: TextStyle(color: tokens.textPrimary)),
          backgroundColor: tokens.surface,
          duration: const Duration(seconds: 4),
        ));
      }
    }
  }

  Future<void> _importData(
      BuildContext context, WidgetRef ref, AppColorTokens tokens) async {
    // 1. Confirm Dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Import Data',
            style: TextStyle(
                color: tokens.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'Importing will replace all current data. This cannot be undone.',
          style: TextStyle(color: tokens.textMuted),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel', style: TextStyle(color: tokens.textMuted))),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Import',
                  style: TextStyle(
                      color: tokens.textPrimary, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      // 2. File Picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final jsonStr = await file.readAsString();

        // 3. Import
        await IsarService.instance.importData(jsonStr);

        // 4. Reload
        ref.invalidate(taskListProvider);
        ref.invalidate(labelsProvider);
        ref.invalidate(archivedTasksProvider);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Data imported successfully.',
                style: TextStyle(color: tokens.textPrimary)),
            backgroundColor: tokens.surface,
            duration: const Duration(seconds: 3),
          ));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'ERR-013/014: Import failed. Invalid format or permissions.',
              style: TextStyle(color: tokens.textPrimary)),
          backgroundColor: tokens.surface,
          duration: const Duration(seconds: 4),
        ));
      }
    }
  }
}

// ─── Reusable section widgets ─────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final AppColorTokens tokens;
  final List<Widget> children;

  const _Section(this.title, this.tokens, this.children);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            )),
        const SizedBox(height: 8),
        ...children.map((w) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: w,
            )),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final String? value;
  final AppColorTokens tokens;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _SettingRow({
    required this.label,
    this.value,
    required this.tokens,
    this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration:
            neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 20),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color:
                    isDestructive ? tokens.errorTextColor : tokens.textPrimary,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            if (value != null)
              Text(value!,
                  style: TextStyle(color: tokens.textMuted, fontSize: 14)),
            if (onTap != null)
              Icon(Icons.chevron_right, color: tokens.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final AppColorTokens tokens;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.value,
    required this.tokens,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(color: tokens.textPrimary, fontSize: 15)),
          ),
          NeuToggle(
            value: value,
            onChanged: onChanged,
            semanticLabel: label,
          ),
        ],
      ),
    );
  }
}
