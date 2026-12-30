import 'package:flutter/material.dart';
import '../models/fit_rex_models.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils_tr.dart';
import '../utils/workout_validators.dart';
import '../widgets/swipe_to_reveal_delete.dart';
import '../widgets/workout_detail_sheet.dart';

class HistoryScreen extends StatefulWidget {
  final FitRexStore store;

  const HistoryScreen({super.key, required this.store});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final focused = store.focusedHistoryMonth;
    final today = DateUtilsTr.dateOnly(DateTime.now());
    final todayKey = DateUtilsTr.toKey(today);
    final selectedKey = DateUtilsTr.toKey(store.selectedHistoryDate);
    final daysInMonth = DateUtilsTr.daysInMonth(focused.year, focused.month);
    final startOffset = DateTime(focused.year, focused.month, 1).weekday - 1;

    final displayedWorkouts =
        _showAll ? store.historyList : store.workoutsForDate(store.selectedHistoryDate);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'ANTRENMAN GÜNLÜĞÜ',
          style: TextStyle(
            color: FitRexColors.gold,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Geçmişin, gücün.',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () => setState(() => _showAll = !_showAll),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: _showAll
                      ? FitRexColors.gold
                      : FitRexColors.cardAlt,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _showAll ? FitRexColors.gold : FitRexColors.border,
                  ),
                ),
                child: Text(
                  _showAll
                      ? 'Takvim'
                      : 'Tüm Antrenmanlar (${store.historyList.length})',
                  style: TextStyle(
                    color: _showAll
                        ? const Color(0xFF111317)
                        : FitRexColors.gold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (!_showAll) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => store.shiftHistoryMonth(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: FitRexColors.gold,
                        visualDensity: VisualDensity.compact,
                      ),
                      Text(DateUtilsTr.formatMonthYear(focused),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                      IconButton(
                        onPressed: () => store.shiftHistoryMonth(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: FitRexColors.gold,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: DateUtilsTr.shortWeekdays
                        .map((w) => Expanded(
                              child: Center(
                                child: Text(w,
                                    style: const TextStyle(
                                        color: FitRexColors.muted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: startOffset + daysInMonth,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      childAspectRatio: 1.15,
                    ),
                    itemBuilder: (_, idx) {
                      if (idx < startOffset) return const SizedBox.shrink();
                      final day = idx - startOffset + 1;
                      final dt = DateTime(focused.year, focused.month, day);
                      final key = DateUtilsTr.toKey(dt);
                      final has = store.hasWorkoutsOnDate(dt);
                      final sel = selectedKey == key;
                      final isToday = todayKey == key;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => store.selectHistoryDate(dt),
                        child: Container(
                          decoration: BoxDecoration(
                            color: sel ? FitRexColors.gold : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: isToday && !sel
                                ? Border.all(
                                    color: FitRexColors.gold.withValues(alpha: 0.6))
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$day',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: sel || isToday
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: sel
                                      ? const Color(0xFF111317)
                                      : (isToday
                                          ? FitRexColors.gold
                                          : FitRexColors.muted),
                                ),
                              ),
                              if (has)
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: sel
                                        ? const Color(0xFF111317)
                                        : FitRexColors.gold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (displayedWorkouts.isNotEmpty)
          ...displayedWorkouts.map((selected) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openReadOnlyHistoryWorkout(context, selected),
                  child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(selected.title,
                                  style: const TextStyle(
                                      fontSize: 15.5, fontWeight: FontWeight.w800)),
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded,
                                  color: FitRexColors.muted),
                              color: FitRexColors.cardAlt,
                              onSelected: (val) {
                                if (val == 'edit') {
                                  _openEditHistorySheet(context, selected);
                                } else if (val == 'save') {
                                  store.saveHistoryToTemplates(selected);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: FitRexColors.green,
                                      content: Text('Kaydedilen Antrenmanlara eklendi!'),
                                    ),
                                  );
                                } else if (val == 'delete') {
                                  _confirmDeleteHistory(context, selected);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined,
                                          color: FitRexColors.gold, size: 19),
                                      SizedBox(width: 8),
                                      Text('Antrenmanı Düzenle'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'save',
                                  child: Row(
                                    children: [
                                      Icon(Icons.bookmark_add_outlined,
                                          color: FitRexColors.gold, size: 19),
                                      SizedBox(width: 8),
                                      Text('Kaydedilen Antrenmanlara Ekle'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          color: FitRexColors.red, size: 19),
                                      SizedBox(width: 8),
                                      Text('Antrenmanı Sil',
                                          style: TextStyle(color: FitRexColors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _StatChip(
                              label: 'Hareket',
                              value: '${selected.items.length}',
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'Volume',
                              value: selected.volume,
                              highlight: true,
                            ),
                            const SizedBox(width: 8),
                            _StatChip(
                              label: 'Süre',
                              value: selected.duration,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ))
        else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Bu tarihte kayıtlı antrenman bulunmuyor. (Noktalı günlere dokunun)',
                style: TextStyle(color: FitRexColors.muted, fontSize: 13),
              ),
            ),
          ),
      ],
    );
  }

  void _openReadOnlyHistoryWorkout(
      BuildContext context, WorkoutHistoryDay selected) {
    final exercises = selected.exercises.isNotEmpty
        ? selected.exercises.map((ex) {
            final unit = ex.isTimeBased ? 'sn' : 'tkr';
            return WorkoutDetailExerciseItem(
              name: ex.name,
              subtitle: ex.region,
              setLines: List.generate(ex.sets.length, (idx) {
                final s = ex.sets[idx];
                final kgStr = s.kg > 0
                    ? '${s.kg % 1 == 0 ? s.kg.toInt() : s.kg} kg × '
                    : '';
                return '${idx + 1}. Set · $kgStr${s.reps} $unit';
              }),
            );
          }).toList()
        : selected.items
            .map((it) => WorkoutDetailExerciseItem(
                  name: it.name,
                  subtitle: it.detail,
                  note: it.note,
                ))
            .toList();

    showWorkoutReadOnlyView(
      context,
      title: selected.title,
      subtitle: selected.dateKey,
      stats: [
        WorkoutDetailStat(label: 'Hareket', value: '${selected.items.length}'),
        WorkoutDetailStat(
            label: 'Volume', value: selected.volume, highlight: true),
        WorkoutDetailStat(label: 'Süre', value: selected.duration),
      ],
      exercises: exercises,
      onEdit: () => _openEditHistorySheet(context, selected),
    );
  }

  void _confirmDeleteHistory(
      BuildContext context, WorkoutHistoryDay selected) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: const Text('Antrenmanı Sil',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          '"${selected.title}" antrenmanını silmek istediğinize emin misiniz?',
          style: const TextStyle(color: FitRexColors.muted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal',
                style: TextStyle(color: FitRexColors.muted)),
          ),
          ElevatedButton(
            onPressed: () {
              widget.store.deleteHistoryWorkout(selected.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: FitRexColors.cardAlt,
                  content: Text('Antrenman geçmişten silindi.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Evet, Sil',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _openEditHistorySheet(
      BuildContext context, WorkoutHistoryDay selected) {
    final List<WorkoutExercise> edited = selected.exercises.isNotEmpty
        ? selected.exercises
            .map((e) => WorkoutExercise(
                  name: e.name,
                  region: e.region,
                  meta: e.meta,
                  isTimeBased: e.isTimeBased,
                  sets: e.sets
                      .map((s) => WorkoutSet(
                          prev: s.prev, kg: s.kg, reps: s.reps, note: s.note))
                      .toList(),
                ))
            .toList()
        : selected.items
            .map((it) => WorkoutExercise(
                  name: it.name,
                  region: 'Genel',
                  meta: '',
                  sets: [WorkoutSet(prev: it.detail, kg: 20, reps: 10)],
                ))
            .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.92,
          minChildSize: 0.45,
          builder: (ctx, scrollCtrl) => Padding(
            padding: EdgeInsets.fromLTRB(
                18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('GEÇMİŞ ANTRENMANI DÜZENLE',
                              style: TextStyle(
                                  color: FitRexColors.gold,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2)),
                          Text(selected.title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16.5, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('İptal',
                          style: TextStyle(color: FitRexColors.muted)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: edited.length,
                    itemBuilder: (_, ei) {
                      final ex = edited[ei];
                      final unit = ex.isTimeBased ? 'sn' : 'tkr';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FitRexColors.cardAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: FitRexColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex.name,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            ...List.generate(ex.sets.length, (si) {
                              final s = ex.sets[si];
                              final row = Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: FitRexColors.surface,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: FitRexColors.border),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text('Set ${si + 1}',
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                    SizedBox(
                                      width: 54,
                                      child: TextFormField(
                                        key: ObjectKey(s),
                                        initialValue: s.kg == s.kg.roundToDouble()
                                            ? '${s.kg.toInt()}'
                                            : '${s.kg}',
                                        textAlign: TextAlign.center,
                                        inputFormatters: [LeadingZeroStripFormatter()],
                                        keyboardType:
                                            const TextInputType.numberWithOptions(
                                                decimal: true),
                                        style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 6, horizontal: 4),
                                        ),
                                        onChanged: (v) {
                                          final p = double.tryParse(
                                              v.replaceAll(',', '.'));
                                          if (p != null) s.kg = p;
                                        },
                                      ),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 4),
                                      child: Text('kg',
                                          style: TextStyle(
                                              color: FitRexColors.muted,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                    SizedBox(
                                      width: 48,
                                      child: TextFormField(
                                        key: ValueKey('${s.hashCode}_rep'),
                                        initialValue: '${s.reps}',
                                        textAlign: TextAlign.center,
                                        inputFormatters: [LeadingZeroStripFormatter()],
                                        keyboardType: TextInputType.number,
                                        style: const TextStyle(
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13),
                                        decoration: const InputDecoration(
                                          isDense: true,
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 6, horizontal: 4),
                                        ),
                                        onChanged: (v) {
                                          final p = int.tryParse(v);
                                          if (p != null && p > 0) s.reps = p;
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: Text(unit,
                                          style: const TextStyle(
                                              color: FitRexColors.muted,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: SwipeToRevealDelete(
                                  borderRadius: 10,
                                  onDelete: () => setModalState(() {
                                    if (ex.sets.length <= 1) {
                                      edited.removeAt(ei);
                                    } else {
                                      ex.sets.removeAt(si);
                                    }
                                  }),
                                  child: row,
                                ),
                              );
                            }),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final last = ex.sets.last;
                                  setModalState(() {
                                    ex.sets.add(WorkoutSet(
                                        prev: last.prev,
                                        kg: last.kg,
                                        reps: last.reps));
                                  });
                                },
                                icon: const Icon(Icons.add_rounded, size: 16),
                                label: const Text('Set Ekle',
                                    style: TextStyle(fontSize: 12.5)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: FitRexColors.gold,
                                  side: const BorderSide(
                                      color: FitRexColors.border),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 7),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      for (final ex in edited) {
                        for (final s in ex.sets) {
                          final kgRes = WorkoutValidator.validateKg(
                              ex.name, ex.region, s.kg);
                          if (!kgRes.isValid) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: FitRexColors.red,
                                content: Text('⚠️ ${kgRes.message}'),
                              ),
                            );
                            return;
                          }
                          final repRes = WorkoutValidator.validateReps(s.reps,
                              isTimeBased: ex.isTimeBased);
                          if (!repRes.isValid) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: FitRexColors.red,
                                content: Text('⚠️ ${repRes.message}'),
                              ),
                            );
                            return;
                          }
                        }
                      }
                      widget.store.updateHistoryDayExercises(selected.id, edited);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: FitRexColors.green,
                          content: Text('Geçmiş antrenman güncellendi!'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FitRexColors.gold,
                      foregroundColor: const Color(0xFF111317),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Değişiklikleri Kaydet ✓',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: FitRexColors.cardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: FitRexColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: FitRexColors.muted, fontSize: 11)),
            const SizedBox(height: 2),
            Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: highlight ? FitRexColors.gold : FitRexColors.text,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
