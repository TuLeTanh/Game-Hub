import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../../core/statistics/achievement_definition.dart';
import 'achievement_viewmodel.dart';

class AchievementScreen extends ConsumerWidget {
  const AchievementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final achievementsState = ref.watch(achievementViewModelProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: achievementsState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) {
            debugPrint('ACHIEVEMENTS ERROR: $err\n$stack');
            return Center(
              child: Text(
                'Không thể tải thành tựu',
                style: AppFont.body.copyWith(color: colors.danger),
              ),
            );
          },
          data: (progressList) {
            final total = progressList.length;
            final unlockedCount = progressList.where((p) => p.unlocked).length;
            final progressPercent = total > 0 ? unlockedCount / total : 0.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề
                  Text(
                    'Achievements',
                    style: AppFont.display.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: Spacing.md),

                  // Thanh tiến trình
                  _buildProgressBanner(context, unlockedCount, total, progressPercent),
                  const SizedBox(height: Spacing.xl),

                  // Danh sách thành tựu
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: progressList.length,
                    separatorBuilder: (context, index) => const SizedBox(height: Spacing.md),
                    itemBuilder: (context, index) {
                      final progress = progressList[index];
                      return _buildAchievementCard(context, progress);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressBanner(
      BuildContext context, int unlocked, int total, double percent) {
    final colors = AppColor.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.lg,
        boxShadow: AppShadow.card,
        border: Border.all(color: colors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TIẾN TRÌNH',
                style: AppFont.caption.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                '$unlocked / $total Đã mở',
                style: AppFont.bodyBold.copyWith(color: colors.accentPrimary),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(Radius.sm),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: colors.surfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(colors.accentPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(BuildContext context, AchievementProgress progress) {
    final colors = AppColor.of(context);
    final def = progress.definition;
    final isUnlocked = progress.unlocked;

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: isUnlocked ? colors.surface : colors.surface.withOpacity(0.6),
        borderRadius: AppRadius.lg,
        boxShadow: AppShadow.card,
        border: Border.all(
          color: isUnlocked ? colors.accentPrimary.withOpacity(0.2) : colors.border.withOpacity(0.5),
          width: isUnlocked ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container
          Container(
            width: Spacing.xxxl + 8,
            height: Spacing.xxxl + 8,
            decoration: BoxDecoration(
              color: isUnlocked ? colors.accentPrimary.withOpacity(0.1) : colors.surfaceElevated,
              borderRadius: AppRadius.md,
            ),
            child: Icon(
              _getIconData(def.icon),
              color: isUnlocked ? colors.accentPrimary : colors.textSecondary.withOpacity(0.5),
              size: 28,
            ),
          ),
          const SizedBox(width: Spacing.md),

          // Detail column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        def.title,
                        style: AppFont.headline.copyWith(
                          color: isUnlocked ? colors.textPrimary : colors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (def.gameId != null) ...[
                      const SizedBox(width: Spacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: AppRadius.sm,
                        ),
                        child: Text(
                          def.gameId == 'snake' ? 'Snake' : 'Caro',
                          style: AppFont.caption.copyWith(
                            color: colors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  def.description,
                  style: AppFont.body.copyWith(
                    color: isUnlocked ? colors.textSecondary : colors.textSecondary.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
                if (isUnlocked && progress.unlockedAt != null) ...[
                  const SizedBox(height: Spacing.sm),
                  Text(
                    'Đã mở: ${_formatDate(progress.unlockedAt!)}',
                    style: AppFont.caption.copyWith(
                      color: colors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: Spacing.sm),

          // Locked/Unlocked status badge
          Icon(
            isUnlocked ? Icons.check_circle : Icons.lock_outline,
            color: isUnlocked ? colors.success : colors.textSecondary.withOpacity(0.4),
            size: 20,
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'flag':
        return Icons.flag;
      case 'compass':
        return Icons.explore;
      case 'star':
        return Icons.star;
      case 'clock':
        return Icons.access_time;
      case 'flame':
        return Icons.local_fire_department;
      case 'apple':
        return Icons.apple;
      case 'trending-up':
        return Icons.trending_up;
      case 'trophy':
        return Icons.emoji_events;
      case 'crown':
        return Icons.workspace_premium;
      case 'repeat':
        return Icons.autorenew;
      case 'award':
        return Icons.military_tech;
      case 'medal':
        return Icons.stars;
      default:
        return Icons.emoji_events;
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }
}
