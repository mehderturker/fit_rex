import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WorkoutDetailExerciseItem {
  final String name;
  final String subtitle;
  final List<String> setLines;
  final String? note;

  const WorkoutDetailExerciseItem({
    required this.name,
    this.subtitle = '',
    this.setLines = const [],
    this.note,
  });
}

class WorkoutDetailStat {
  final String label;
  final String value;
  final bool highlight;

  const WorkoutDetailStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });
}

/// Opens a clean read-only workout detail page with a pinned top-right "Düzenle" button.
void showWorkoutReadOnlyView(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<WorkoutDetailStat> stats,
  required List<WorkoutDetailExerciseItem> exercises,
  required VoidCallback onEdit,
  Widget? bottomAction,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (pageCtx) => Scaffold(
        backgroundColor: FitRexColors.bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: subtitle != null && subtitle.isNotEmpty ? 120 : 96,
              backgroundColor: FitRexColors.bg,
              surfaceTintColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                color: FitRexColors.gold,
                onPressed: () => Navigator.pop(pageCtx),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(pageCtx);
                      onEdit();
                    },
                    icon: const Icon(Icons.edit_outlined,
                        size: 17, color: FitRexColors.gold),
                    label: const Text(
                      'Düzenle',
                      style: TextStyle(
                        color: FitRexColors.gold,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: FitRexColors.gold.withValues(alpha: 0.14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                        side: BorderSide(
                            color: FitRexColors.gold.withValues(alpha: 0.35)),
                      ),
                    ),
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(52, 0, 118, 14),
                title: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FitRexColors.text,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                background: subtitle != null && subtitle.isNotEmpty
                    ? Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(52, 0, 118, 38),
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: FitRexColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (stats.isNotEmpty) ...[
                    Row(
                      children: stats
                          .map((st) => Expanded(
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: st.highlight
                                        ? FitRexColors.gold
                                            .withValues(alpha: 0.14)
                                        : FitRexColors.card,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: st.highlight
                                          ? FitRexColors.gold
                                              .withValues(alpha: 0.4)
                                          : FitRexColors.border,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        st.label,
                                        style: const TextStyle(
                                          color: FitRexColors.muted,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        st.value,
                                        style: TextStyle(
                                          color: st.highlight
                                              ? FitRexColors.gold
                                              : FitRexColors.text,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (exercises.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Bu antrenmanda henüz hareket bulunmuyor.',
                          style: TextStyle(color: FitRexColors.muted),
                        ),
                      ),
                    )
                  else
                    ...List.generate(exercises.length, (i) {
                      final ex = exercises[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: FitRexColors.gold
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: const TextStyle(
                                          color: FitRexColors.gold,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ex.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          if (ex.subtitle.isNotEmpty)
                                            Text(
                                              ex.subtitle,
                                              style: const TextStyle(
                                                color: FitRexColors.muted,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (ex.setLines.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  ...ex.setLines.map(
                                    (line) => Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 5),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 7),
                                      decoration: BoxDecoration(
                                        color: FitRexColors.cardAlt,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: FitRexColors.border),
                                      ),
                                      child: Text(
                                        line,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: FitRexColors.text,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (ex.note != null && ex.note!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    ex.note!,
                                    style: const TextStyle(
                                      color: FitRexColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  if (bottomAction != null) ...[
                    const SizedBox(height: 8),
                    bottomAction,
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
