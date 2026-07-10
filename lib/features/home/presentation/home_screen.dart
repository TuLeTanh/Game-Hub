import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import 'home_viewmodel.dart';
import '../../../core/audio/audio_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final homeState = ref.watch(homeViewModelProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'POCKET ARCADE',
                    style: AppFont.display.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    'Your personal offline game station',
                    style: AppFont.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.xl),

              homeState.when(
                loading: () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue Playing',
                      style: AppFont.title.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: Spacing.md),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: Spacing.xxl),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    const SizedBox(height: Spacing.xl),
                  ],
                ),
                error: (err, stack) {
                  debugPrint('HOME STATE ERROR: $err\n$stack');
                  return const SizedBox.shrink(); // Ẩn hẳn section đi khi lỗi
                },
                data: (games) {
                  if (games.isEmpty) {
                    return const SizedBox.shrink(); // Ẩn hẳn section đi khi rỗng
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Continue Playing',
                        style: AppFont.title.copyWith(color: colors.textPrimary),
                      ),
                      const SizedBox(height: Spacing.md),
                      Column(
                        children: games.map((game) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: Spacing.md),
                            padding: const EdgeInsets.all(Spacing.md),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: AppRadius.lg,
                              boxShadow: AppShadow.card,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: Spacing.xxxl,
                                  height: Spacing.xxxl,
                                  decoration: BoxDecoration(
                                    color: colors.surfaceElevated,
                                    borderRadius: AppRadius.sm,
                                  ),
                                  child: Icon(
                                    game.icon == 'grid' ? Icons.grid_on : Icons.sports_esports,
                                    color: colors.accentPrimary,
                                  ),
                                ),
                                const SizedBox(width: Spacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        game.name,
                                        style: AppFont.headline.copyWith(color: colors.textPrimary),
                                      ),
                                      const SizedBox(height: Spacing.xs),
                                      Text(
                                        'Score: ${game.score}',
                                        style: AppFont.caption.copyWith(color: colors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    ref.read(audioServiceProvider).play(SoundEffect.tap);
                                    await context.push('/game/${game.id}');
                                    ref.read(homeViewModelProvider.notifier).refresh();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.accentPrimary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Spacing.md,
                                      vertical: Spacing.sm,
                                    ),
                                  ),
                                  child: const Text('Resume'),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: Spacing.xl),
                    ],
                  );
                },
              ),

              // Discover Library Shortcut Card
              Text(
                'Discover',
                style: AppFont.title.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: Spacing.md),
              InkWell(
                onTap: () => context.go('/library'),
                borderRadius: AppRadius.lg,
                child: Container(
                  padding: const EdgeInsets.all(Spacing.lg),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.lg,
                    boxShadow: AppShadow.card,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Browse Game Library',
                              style: AppFont.headline.copyWith(color: colors.textPrimary),
                            ),
                            const SizedBox(height: Spacing.sm),
                            Text(
                              'Select from timeless offline classics and play immediately.',
                              style: AppFont.caption.copyWith(color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Icon(
                        Icons.chevron_right,
                        color: colors.accentPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
