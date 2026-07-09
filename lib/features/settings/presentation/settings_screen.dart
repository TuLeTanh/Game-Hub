import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import 'settings_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final settingsState = ref.watch(settingsViewModelProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tiêu đề
              Text(
                'Settings',
                style: AppFont.display.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: Spacing.xl),

              settingsState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) {
                  debugPrint('SETTINGS STATE ERROR: $err\n$stack');
                  return Center(
                    child: Text(
                      'Không thể tải cài đặt',
                      style: AppFont.body.copyWith(color: colors.danger),
                    ),
                  );
                },
                data: (settings) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Group 1: Gameplay Options Card
                      _buildSectionTitle(context, 'GAMEPLAY OPTIONS'),
                      const SizedBox(height: Spacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.lg,
                          boxShadow: AppShadow.card,
                        ),
                        child: Column(
                          children: [
                            _buildSwitchRow(
                              context: context,
                              title: 'Mute Sound Effects',
                              value: settings.isMuted,
                              onChanged: (val) => ref
                                  .read(settingsViewModelProvider.notifier)
                                  .updateMuted(val),
                            ),
                            Divider(color: colors.border, height: 1),
                            _buildSwitchRow(
                              context: context,
                              title: 'Enable Haptic Feedback',
                              value: settings.isHapticEnabled,
                              onChanged: (val) => ref
                                  .read(settingsViewModelProvider.notifier)
                                  .updateHaptic(val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Spacing.xl),

                      // Group 2: Appearance Options Card
                      _buildSectionTitle(context, 'APPEARANCE'),
                      const SizedBox(height: Spacing.sm),
                      Container(
                        padding: const EdgeInsets.all(Spacing.md),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.lg,
                          boxShadow: AppShadow.card,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Theme Mode',
                              style: AppFont.body.copyWith(color: colors.textPrimary),
                            ),
                            const Spacer(),
                            DropdownButton<String>(
                              value: settings.selectedTheme,
                              dropdownColor: colors.surface,
                              underline: const SizedBox(),
                              style: AppFont.bodyBold.copyWith(color: colors.accentPrimary),
                              items: const [
                                DropdownMenuItem(value: 'Default', child: Text('Default')),
                                DropdownMenuItem(value: 'Light', child: Text('Light')),
                                DropdownMenuItem(value: 'Dark', child: Text('Dark')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  ref.read(settingsViewModelProvider.notifier).updateTheme(val);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Spacing.xl),

                      // Group 3: About Card
                      _buildSectionTitle(context, 'ABOUT'),
                      const SizedBox(height: Spacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.md,
                          vertical: Spacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: AppRadius.lg,
                          boxShadow: AppShadow.card,
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(context, 'Developer', 'Tu Le Tuan Anh'),
                            const SizedBox(height: Spacing.md),
                            Divider(color: colors.border, height: 1),
                            const SizedBox(height: Spacing.md),
                            _buildInfoRow(context, 'Version', '1.0.0 (Flutter Build)'),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      child: Text(
        text,
        style: AppFont.caption.copyWith(color: AppColor.of(context).textSecondary),
      ),
    );
  }

  Widget _buildSwitchRow({
    required BuildContext context,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colors = AppColor.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        children: [
          Text(
            title,
            style: AppFont.body.copyWith(color: colors.textPrimary),
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: colors.accentPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final colors = AppColor.of(context);
    return Row(
      children: [
        Text(
          label,
          style: AppFont.body.copyWith(color: colors.textPrimary),
        ),
        const Spacer(),
        Text(
          value,
          style: AppFont.bodyBold.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
