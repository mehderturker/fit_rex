import 'package:flutter/material.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils_tr.dart';
import 'calories_screen.dart';

class HomeScreen extends StatelessWidget {
  final FitRexStore store;
  final VoidCallback onStartWorkout;
  final VoidCallback onOpenCalories;

  const HomeScreen({
    super.key,
    required this.store,
    required this.onStartWorkout,
    required this.onOpenCalories,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekDays = store.currentWeekDays;
    final doneCount = weekDays.where((d) => d.done).length;
    final kcal = store.totalKcal;
    final pct = (kcal / store.kcalGoal).clamp(0.0, 1.0);
    final rem = (store.kcalGoal - kcal).clamp(0, 99999);
    final over = (kcal - store.kcalGoal).clamp(0, 99999);
    final calorieColor = calorieProgressColor(kcal, store.kcalGoal);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'ANA SAYFA',
          style: TextStyle(
            color: FitRexColors.gold,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Merhaba, Türker',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),

        // Haftalık Takvim Kartı
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('Bu Hafta',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                    const SizedBox(width: 8),
                    Text('$doneCount / 7 gün tamamlandı',
                        style: const TextStyle(color: FitRexColors.muted, fontSize: 12.5)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: weekDays.map((d) {
                    final bg = d.done
                        ? FitRexColors.green.withValues(alpha: 0.16)
                        : d.isToday
                            ? FitRexColors.gold.withValues(alpha: 0.14)
                            : FitRexColors.cardAlt;
                    final border = d.done
                        ? FitRexColors.green.withValues(alpha: 0.5)
                        : d.isToday
                            ? FitRexColors.gold
                            : Colors.transparent;
                    final fg = d.done
                        ? const Color(0xFF6EE7B7)
                        : d.isToday
                            ? FitRexColors.gold
                            : FitRexColors.text;
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          children: [
                            Text(d.label,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: d.done || d.isToday ? fg : FitRexColors.muted)),
                            const SizedBox(height: 3),
                            Text(d.done ? '✓' : '${d.dayNum}',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w800, color: fg)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Günlük Kalori Kartı
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenCalories,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text('Günlük kalori',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: FitRexColors.muted, fontSize: 13)),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '↗ Detay',
                        style: TextStyle(
                            color: FitRexColors.gold,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$kcal',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace'),
                      ),
                      Text(
                        ' / ${store.kcalGoal} kcal',
                        style: const TextStyle(
                            color: FitRexColors.muted,
                            fontSize: 14,
                            fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 8,
                      backgroundColor: FitRexColors.cardAlt,
                      valueColor: AlwaysStoppedAnimation(calorieColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Hedefin %${(pct * 100).round()}\'i',
                          style: const TextStyle(color: FitRexColors.muted, fontSize: 12.5)),
                      Text(
                        over > 0 ? '$over kcal aşıldı' : '$rem kcal kaldı',
                        style: TextStyle(
                            color: calorieColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'P ${store.totalProtein}/${store.pGoal}g · K ${store.totalCarbs}/${store.cGoal}g · Y ${store.totalFat}/${store.fGoal}g',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: FitRexColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => showCalorieHistorySheet(context, store),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: FitRexColors.cardAlt,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: FitRexColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.history_rounded,
                                  size: 13, color: FitRexColors.gold),
                              const SizedBox(width: 4),
                              Text(
                                'Geçmiş (${store.calorieHistory.length})',
                                style: const TextStyle(
                                  color: FitRexColors.text,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Antrenman Kartı
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('BUGÜNÜN ANTRENMANI',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: FitRexColors.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1)),
                    ),
                    const SizedBox(width: 8),
                    Text(DateUtilsTr.formatDayMonthWeekday(now),
                        style: const TextStyle(color: FitRexColors.muted, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  store.hasActiveWorkout
                      ? store.activeWorkoutName
                      : '${store.savedWorkouts.length} kayıtlı program hazır',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  store.hasActiveWorkout
                      ? '${store.exercises.length} egzersiz · ${store.totalSets} set devam ediyor'
                      : 'Yeni antrenman başlat veya kayıtlı programlarından seç',
                  style: const TextStyle(color: FitRexColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onStartWorkout,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      store.hasActiveWorkout ? 'Antrenmana Devam Et' : 'Antrenmanlara Git',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FitRexColors.gold,
                      foregroundColor: const Color(0xFF111317),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
