import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../../core/statistics/global_and_game_stats.dart';
import 'statistics_viewmodel.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final statsState = ref.watch(statisticsViewModelProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: statsState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) {
            debugPrint('STATS ERROR: $err\n$stack');
            return Center(
              child: Text(
                'Không thể tải thống kê',
                style: AppFont.body.copyWith(color: colors.danger),
              ),
            );
          },
          data: (data) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Màn hình Thống kê tiêu đề
                  Text(
                    'Statistics',
                    style: AppFont.display.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: Spacing.xl),

                  // Card Tổng quan Global Statistics
                  _buildGlobalCard(context, data),
                  const SizedBox(height: Spacing.xxl),

                  // Tiêu đề Thống kê theo game
                  Text(
                    'PER GAME STATISTICS',
                    style: AppFont.caption.copyWith(
                      color: colors.textSecondary,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: Spacing.md),

                  // Grid các Card theo Game
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      mainAxisSpacing: Spacing.md,
                      crossAxisSpacing: Spacing.md,
                    ),
                    itemCount: data.gameStats.length,
                    itemBuilder: (context, index) {
                      final gameStat = data.gameStats[index];
                      return _buildGameCard(context, gameStat);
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

  Widget _buildGlobalCard(BuildContext context, GlobalAndGameStats data) {
    final colors = AppColor.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.accentPrimary, colors.accentPrimary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.lg,
        boxShadow: AppShadow.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OVERVIEW',
            style: AppFont.caption.copyWith(
              color: Colors.white70,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: Spacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildGlobalMetric('Games Played', '${data.totalGamesPlayed}', Colors.white),
              _buildGlobalMetric('Play Time', _formatPlayTime(data.totalPlayTimeSeconds), Colors.white),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: Spacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildGlobalMetric(
                'Streak (Current / Best)',
                '${data.currentStreak} / ${data.longestStreak} ngày',
                Colors.white,
              ),
              _buildGlobalMetric('Favorite Game', data.favoriteGame, Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalMetric(String label, String value, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFont.caption.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          value,
          style: AppFont.headline.copyWith(color: textColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildGameCard(BuildContext context, GameStatsData stats) {
    final colors = AppColor.of(context);

    return Container(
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
            children: [
              Container(
                width: Spacing.xxxl,
                height: Spacing.xxxl,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: AppRadius.sm,
                ),
                child: Icon(
                  stats.icon == 'grid_on' ? Icons.grid_on : Icons.sports_esports,
                  color: colors.accentPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Text(
            stats.displayName,
            style: AppFont.headline.copyWith(color: colors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          _buildStatRow(context, 'High Score', '${stats.highScore}'),
          const SizedBox(height: Spacing.xs),
          _buildStatRow(context, 'Played', '${stats.gamesPlayed} ván'),
          const SizedBox(height: Spacing.xs),
          _buildStatRow(context, 'Time', _formatPlayTime(stats.totalPlayTimeSeconds)),
        ],
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    final colors = AppColor.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppFont.caption.copyWith(color: colors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          value,
          style: AppFont.caption.copyWith(color: colors.textPrimary, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String _formatPlayTime(int totalSeconds) {
    if (totalSeconds < 60) {
      return '$totalSeconds giây';
    }
    final minutes = totalSeconds ~/ 60;
    if (minutes < 60) {
      return '$minutes phút';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    return remainingMinutes == 0 ? '$hours giờ' : '$hours giờ $remainingMinutes phút';
  }
}
