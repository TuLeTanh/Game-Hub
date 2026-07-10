import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../home/presentation/home_viewmodel.dart';
import '../domain/entities/library_game.dart';
import 'library_viewmodel.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final libraryState = ref.watch(libraryViewModelProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tiêu đề
            Padding(
              padding: const EdgeInsets.only(
                left: Spacing.lg,
                right: Spacing.lg,
                top: Spacing.lg,
                bottom: Spacing.sm,
              ),
              child: Text(
                'Library',
                style: AppFont.display.copyWith(color: colors.textPrimary),
              ),
            ),

            // Danh sách cờ dạng lưới
            Expanded(
              child: libraryState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(
                  child: Text(
                    'Không thể tải danh sách cờ',
                    style: AppFont.body.copyWith(color: colors.danger),
                  ),
                ),
                data: (games) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(Spacing.lg),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 180,
                      childAspectRatio: 0.78,
                      mainAxisSpacing: Spacing.md,
                      crossAxisSpacing: Spacing.md,
                    ),
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      final isInstalled = game.publishState == GamePublishState.installed;

                      return Opacity(
                        opacity: isInstalled ? 1.0 : 0.6,
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadius.lg,
                            boxShadow: AppShadow.card,
                          ),
                          child: InkWell(
                            onTap: isInstalled
                                ? () async {
                                    await context.push('/game/${game.id}');
                                    ref.read(homeViewModelProvider.notifier).refresh();
                                  }
                                : null,
                            borderRadius: AppRadius.lg,
                            child: Padding(
                              padding: const EdgeInsets.all(Spacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Hàng trên: Icon + Favorite Button
                                  Row(
                                    children: [
                                      Container(
                                        width: Spacing.xxxl,
                                        height: Spacing.xxxl,
                                        decoration: BoxDecoration(
                                          color: colors.surfaceElevated,
                                          borderRadius: AppRadius.sm,
                                        ),
                                        child: Icon(
                                          game.icon == 'grid' || game.icon == 'grid_on'
                                              ? Icons.grid_on
                                              : Icons.sports_esports,
                                          color: isInstalled
                                              ? colors.accentPrimary
                                              : colors.textSecondary,
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: isInstalled
                                            ? () => ref
                                                .read(libraryViewModelProvider.notifier)
                                                .toggleFavorite(game.id)
                                            : null,
                                        icon: Icon(
                                          game.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: game.isFavorite
                                              ? colors.danger
                                              : colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: Spacing.md),

                                  // Thông tin chi tiết game
                                  Text(
                                    game.name,
                                    style: AppFont.headline.copyWith(
                                      color: isInstalled
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: Spacing.xs),
                                  Text(
                                    game.category,
                                    style: AppFont.caption.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  const Spacer(),

                                  // Badge trạng thái
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Spacing.sm,
                                      vertical: Spacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceElevated,
                                      borderRadius: AppRadius.sm,
                                    ),
                                    child: Text(
                                      isInstalled ? 'INSTALLED' : 'COMING SOON',
                                      style: AppFont.caption.copyWith(
                                        color: isInstalled
                                            ? colors.success
                                            : colors.textSecondary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
