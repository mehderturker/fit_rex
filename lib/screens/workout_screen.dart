import 'package:flutter/material.dart';
import '../models/fit_rex_models.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/workout_validators.dart';
import '../widgets/exercise_animation_view.dart';
import '../widgets/swipe_to_reveal_delete.dart';
import '../widgets/workout_detail_sheet.dart';
import 'regions_screen.dart';

class WorkoutScreen extends StatelessWidget {
  final FitRexStore store;
  final VoidCallback onWorkoutFinished;

  const WorkoutScreen({
    super.key,
    required this.store,
    required this.onWorkoutFinished,
  });

  @override
  Widget build(BuildContext context) {
    if (!store.hasActiveWorkout || store.workoutMinimized) {
      return _buildLanding(context);
    }
    return _buildActiveWorkout(context);
  }

  Widget _buildLanding(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'ANTRENMAN MERKEZİ',
          style: TextStyle(
            color: FitRexColors.gold,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 2),
        const Text('Antrenmanlar',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),

        // + Yeni Antrenman & Antrenman Kaydet butonları
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _openStartNewDialog(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const Text('Yeni Antrenman',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.gold,
              foregroundColor: const Color(0xFF111317),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openSaveWorkoutChooser(context),
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: const Text('Antrenman Kaydet',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FitRexColors.gold,
                  side: const BorderSide(color: FitRexColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RegionsPickerPage(
                        store: store,
                        isBrowseOnly: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Hareketleri Gör',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FitRexColors.text,
                  side: const BorderSide(color: FitRexColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text('Kaydedilen Antrenmanlar',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 8),
            Text('${store.savedWorkouts.length} program',
                style: const TextStyle(color: FitRexColors.muted, fontSize: 12.5)),
          ],
        ),
        const SizedBox(height: 10),

        if (store.savedWorkouts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Henüz kaydedilmiş antrenmanın yok. "Antrenman Kaydet" ile yeni bir program oluşturabilir veya geçmişten seçebilirsin.',
                style: TextStyle(color: FitRexColors.muted, fontSize: 13),
              ),
            ),
          )
        else
          ...store.savedWorkouts.map((sw) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openReadOnlySavedWorkout(context, sw),
                  child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sw.name,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  Text(
                                    sw.exercises.map((e) => e.name).join(' · '),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: FitRexColors.muted,
                                        fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded,
                                  color: FitRexColors.muted),
                              color: FitRexColors.cardAlt,
                              onSelected: (val) {
                                if (val == 'edit') {
                                  _openEditSavedWorkoutSheet(context, sw);
                                } else if (val == 'delete') {
                                  _confirmDeleteSaved(context, sw);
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
                                      Flexible(
                                        child: Text(
                                          'Düzenle & Hareket Ekle',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          color: Color(0xFFFF8E95), size: 19),
                                      SizedBox(width: 8),
                                      Text('Sil',
                                          style: TextStyle(
                                              color: Color(0xFFFF8E95))),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${sw.exercises.length} hareket',
                                style: const TextStyle(
                                    color: FitRexColors.gold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                            ElevatedButton.icon(
                              onPressed: () => store.startSavedWorkout(sw),
                              icon: const Icon(Icons.play_arrow_rounded, size: 18),
                              label: const Text('Başlat',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800, fontSize: 13)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: FitRexColors.gold,
                                foregroundColor: const Color(0xFF111317),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildActiveWorkout(BuildContext context) {
    final total = store.totalSets;
    final done = store.completedSets;
    final progress = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    double liveVolume = 0;
    for (final ex in store.exercises) {
      for (final s in ex.sets) {
        if (s.done) liveVolume += s.kg * s.reps;
      }
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
        Row(
          children: [
            IconButton(
              onPressed: store.minimizeActiveWorkout,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 26),
              color: FitRexColors.gold,
              tooltip: 'Küçült',
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AKTİF ANTRENMAN',
                    style: TextStyle(
                      color: FitRexColors.gold,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                    ),
                  ),
                  Text(store.activeWorkoutName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(store.formattedWorkoutElapsed,
                    style: const TextStyle(
                        color: FitRexColors.gold,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace')),
                Text('$done / $total set',
                    style: const TextStyle(
                        color: FitRexColors.muted, fontSize: 12)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: FitRexColors.cardAlt,
            valueColor: const AlwaysStoppedAnimation(FitRexColors.green),
          ),
        ),

        if (store.restSecondsLeft > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: FitRexColors.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: FitRexColors.gold.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DİNLENME SAYACI',
                        style: TextStyle(
                            color: FitRexColors.gold,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800)),
                    Text(_formatSec(store.restSecondsLeft),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace')),
                  ],
                ),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => store.addRest(15),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: FitRexColors.text,
                        side: const BorderSide(color: FitRexColors.border),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('+15 sn', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      onPressed: store.stopRest,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: FitRexColors.muted,
                        side: const BorderSide(color: FitRexColors.border),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Atla', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),
        if (store.exercises.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Text('Henüz hareket eklenmedi',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 4),
                  const Text(
                    'Aşağıdaki "Hareket Ekle" butonundan bölgelere göre hareket seçebilirsin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: FitRexColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          ...List.generate(store.exercises.length, (ei) {
            final ex = store.exercises[ei];
            final rec = store.recordForExercise(ex.name);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ex.name,
                                    style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800)),
                                if (rec != null) ...[
                                  const SizedBox(height: 3),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6),
                                    onTap: () => _openExerciseStatsSheet(
                                        context, store, ex.name, rec),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: FitRexColors.gold
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'PR: ${rec.maxKg % 1 == 0 ? rec.maxKg.toInt() : rec.maxKg} kg × ${rec.repsAtMaxKg}',
                                        style: const TextStyle(
                                          color: FitRexColors.gold,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hareket Notu',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _openExerciseNoteDialog(
                                context, ei, ex.name, ex.note),
                            icon: Icon(
                              Icons.sticky_note_2_outlined,
                              color: ex.note.isNotEmpty
                                  ? FitRexColors.gold
                                  : FitRexColors.muted,
                              size: 20,
                            ),
                          ),
                          if (hasExactExerciseAnimation(ex.name))
                            IconButton(
                              tooltip: 'Nasıl Yapılır?',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => showExerciseDemoSheet(
                                context,
                                name: ex.name,
                                region: ex.region,
                                meta: ex.meta,
                              ),
                              icon: const Icon(
                                Icons.play_circle_outline_rounded,
                                color: FitRexColors.gold,
                                size: 21,
                              ),
                            ),
                        ],
                      ),
                      if (ex.note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: FitRexColors.cardAlt,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: FitRexColors.border),
                          ),
                          child: Text(
                            ex.note,
                            style: const TextStyle(
                              color: FitRexColors.muted,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      ...List.generate(ex.sets.length, (si) {
                        final s = ex.sets[si];
                        final row = _SetRowWidget(
                          key: ObjectKey(s),
                          index: si,
                          set: s,
                          exerciseName: ex.name,
                          region: ex.region,
                          isTimeBased: ex.isTimeBased,
                          unitLabel: ex.isTimeBased ? 'sn' : 'tkr',
                          acknowledgedThreshold:
                              store.acknowledgedThresholdFor(ex.name),
                          onAcknowledgeThreshold: (t, kg) {
                            store.acknowledgeWeightThreshold(ex.name, t);
                            store.updateSetKg(ei, si, kg);
                          },
                          onKgChanged: (v) => store.updateSetKg(ei, si, v),
                          onRepsChanged: (v) => store.updateSetReps(ei, si, v),
                          onToggleDone: () => store.toggleSetDone(ei, si),
                          onOpenNote: () =>
                              _openNoteDialog(context, ei, si, s.note),
                          onCycleSetType: () => store.cycleSetType(ei, si),
                          isNewPr: store.isNewPrSet(ex.name, s),
                        );
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SwipeToRevealDelete(
                            borderRadius: 12,
                            onDelete: () => store.removeSetAt(ei, si),
                            child: row,
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => store.addSet(ei),
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('Set Ekle',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: FitRexColors.gold,
                            side: const BorderSide(color: FitRexColors.border),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RegionsPickerPage(store: store),
                    ),
                  );
                },
                icon: const Icon(Icons.accessibility_new_rounded, size: 18),
                label: const Text('Hareket Ekle (Bölgeler)',
                    style: TextStyle(fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FitRexColors.gold,
                  side: const BorderSide(color: FitRexColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () => openCustomExerciseSheet(context, store),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Özel', style: TextStyle(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: FitRexColors.gold,
                side: const BorderSide(color: FitRexColors.border),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: FitRexColors.bg,
            border: Border(top: BorderSide(color: FitRexColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (store.exercises.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${store.exercises.length} hareket',
                          style: const TextStyle(
                              color: FitRexColors.muted, fontSize: 12)),
                      Text('Tamamlanan Hacim: ${liveVolume.round()} kg',
                          style: const TextStyle(
                              color: FitRexColors.gold,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: store.exercises.isEmpty
                          ? null
                          : () => confirmAndFinishWorkout(
                                context,
                                store,
                                onWorkoutFinished,
                              ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FitRexColors.gold,
                        foregroundColor: const Color(0xFF111317),
                        disabledBackgroundColor: FitRexColors.cardAlt,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        'Antrenmanı Bitir ✓',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: const Color(0xFF4C171C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFF992E38)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _confirmCancelActive(context),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_outline_rounded,
                                color: Color(0xFFFF8E95), size: 18),
                            SizedBox(width: 4),
                            Text('İptal',
                                style: TextStyle(
                                    color: Color(0xFFFF8E95),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openReadOnlySavedWorkout(BuildContext context, SavedWorkout sw) {
    final totalSets = sw.exercises.fold<int>(0, (s, e) => s + e.sets.length);
    showWorkoutReadOnlyView(
      context,
      title: sw.name,
      subtitle: 'Kayıtlı Antrenman Programı',
      stats: [
        WorkoutDetailStat(label: 'Hareket', value: '${sw.exercises.length}'),
        WorkoutDetailStat(label: 'Toplam Set', value: '$totalSets'),
      ],
      exercises: sw.exercises.map((ex) {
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
      }).toList(),
      onEdit: () => _openEditSavedWorkoutSheet(context, sw),
      bottomAction: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            store.startSavedWorkout(sw);
          },
          icon: const Icon(Icons.play_arrow_rounded, size: 20),
          label: const Text('Antrenmanı Başlat',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
          style: ElevatedButton.styleFrom(
            backgroundColor: FitRexColors.gold,
            foregroundColor: const Color(0xFF111317),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
    );
  }

  void _openEditSavedWorkoutSheet(BuildContext context, SavedWorkout sw) {
    final nameCtrl = TextEditingController(text: sw.name);
    final List<WorkoutExercise> edited =
        sw.exercises.map((e) => e.copyReset()).toList();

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
          initialChildSize: 0.72,
          maxChildSize: 0.9,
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
                    const Text('PROGRAMI DÜZENLE',
                        style: TextStyle(
                            color: FitRexColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2)),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('İptal',
                          style: TextStyle(color: FitRexColors.muted)),
                    ),
                  ],
                ),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Program Adı *'),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: edited.length,
                    itemBuilder: (_, ei) {
                      final ex = edited[ei];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SwipeToRevealDelete(
                          borderRadius: 12,
                          onDelete: () =>
                              setModalState(() => edited.removeAt(ei)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: FitRexColors.cardAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: FitRexColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(ex.name,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14)),
                                          const SizedBox(height: 2),
                                          Text('${ex.sets.length} set',
                                              style: const TextStyle(
                                                  color: FitRexColors.gold,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hareketi Sil',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => setModalState(
                                          () => edited.removeAt(ei)),
                                      icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: Color(0xFFFF8E95)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...List.generate(ex.sets.length, (si) {
                                  final s = ex.sets[si];
                                  final kgStr = s.kg == s.kg.roundToDouble()
                                      ? s.kg.toInt().toString()
                                      : s.kg.toString();
                                  final unitLabel =
                                      ex.isTimeBased ? 'sn' : 'tekrar';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 46,
                                          child: Text(
                                            '${si + 1}. Set',
                                            style: const TextStyle(
                                              color: FitRexColors.muted,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: TextFormField(
                                            key: ValueKey(
                                                'edit_${ei}_${si}_kg_${ex.sets.length}'),
                                            initialValue: kgStr,
                                            keyboardType: const TextInputType
                                                .numberWithOptions(
                                                decimal: true),
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontFamily: 'monospace'),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8),
                                              suffixText: 'kg',
                                              suffixStyle: TextStyle(
                                                  color: FitRexColors.muted,
                                                  fontSize: 11.5),
                                            ),
                                            onChanged: (v) {
                                              final parsed = double.tryParse(
                                                  v.replaceAll(',', '.'));
                                              if (parsed != null &&
                                                  parsed >= 0) {
                                                s.kg = parsed;
                                              }
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextFormField(
                                            key: ValueKey(
                                                'edit_${ei}_${si}_reps_${ex.sets.length}'),
                                            initialValue: '${s.reps}',
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontFamily: 'monospace'),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 8),
                                              suffixText: unitLabel,
                                              suffixStyle: const TextStyle(
                                                  color: FitRexColors.muted,
                                                  fontSize: 11.5),
                                            ),
                                            onChanged: (v) {
                                              final parsed = int.tryParse(v);
                                              if (parsed != null &&
                                                  parsed > 0) {
                                                s.reps = parsed;
                                              }
                                            },
                                          ),
                                        ),
                                        if (ex.sets.length > 1)
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                                minWidth: 28, minHeight: 28),
                                            onPressed: () => setModalState(
                                                () => ex.sets.removeAt(si)),
                                            icon: const Icon(
                                                Icons.close_rounded,
                                                size: 16,
                                                color: FitRexColors.muted),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () {
                                      setModalState(() {
                                        final last = ex.sets.isNotEmpty
                                            ? ex.sets.last
                                            : WorkoutSet(
                                                prev: '-', kg: 20, reps: 10);
                                        ex.sets.add(WorkoutSet(
                                          prev: last.prev,
                                          kg: last.kg,
                                          reps: last.reps,
                                        ));
                                      });
                                    },
                                    icon: const Icon(Icons.add_rounded,
                                        size: 16, color: FitRexColors.gold),
                                    label: const Text(
                                      'Set Ekle',
                                      style: TextStyle(
                                        color: FitRexColors.gold,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegionsPickerPage(
                          store: store,
                          onExercisePicked: (ex) {
                            setModalState(() => edited.add(ex));
                          },
                          onExerciseRemoved: (ex) {
                            setModalState(() => edited.remove(ex));
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Bölgelerden Hareket Ekle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FitRexColors.gold,
                    side: const BorderSide(color: FitRexColors.border),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: edited.isEmpty
                        ? null
                        : () {
                            store.updateSavedWorkout(
                                sw.id, nameCtrl.text, edited);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: FitRexColors.green,
                                content: Text('Program güncellendi!'),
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

  void _confirmDeleteSaved(BuildContext context, SavedWorkout sw) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: const Text('Programı Sil',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          '"${sw.name}" programını silmek istediğinize emin misiniz?',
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
              store.deleteSavedWorkout(sw.id);
              Navigator.pop(ctx);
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

  void _confirmCancelActive(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: const Text('Antrenmanı İptal Et',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Devam eden antrenmanı kaydetmeden iptal etmek istediğinize emin misiniz?',
          style: TextStyle(color: FitRexColors.muted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Devam Et',
                style: TextStyle(color: FitRexColors.gold)),
          ),
          ElevatedButton(
            onPressed: () {
              store.cancelActiveWorkout();
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('İptal Et',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _openStartNewDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: 'Yeni Antrenman');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Yeni Antrenman Başlat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(
              'Bitirdiğinde otomatik olarak Geçmiş sekmesine eklenir.',
              style: TextStyle(color: FitRexColors.muted, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Antrenman Adı'),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  store.startNewWorkout(nameCtrl.text);
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: FitRexColors.gold,
                  foregroundColor: const Color(0xFF111317),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Başlat ▶',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSaveWorkoutChooser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Antrenman Kaydet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Nasıl bir antrenman kaydetmek istersin?',
                style: TextStyle(color: FitRexColors.muted, fontSize: 13)),
            const SizedBox(height: 14),
            ListTile(
              tileColor: FitRexColors.cardAlt,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: FitRexColors.border)),
              leading: const Icon(Icons.edit_calendar_rounded,
                  color: FitRexColors.gold),
              title: const Text('Yeni Antrenman Oluştur',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Bölgelerden hareket seçerek yeni program kaydet',
                  style: TextStyle(color: FitRexColors.muted, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _openCreateTemplateSheet(context);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              tileColor: FitRexColors.cardAlt,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: FitRexColors.border)),
              leading:
                  const Icon(Icons.history_rounded, color: FitRexColors.gold),
              title: const Text('Geçmişten Seç',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Geçmişteki son 5 antrenmandan birini kaydet',
                  style: TextStyle(color: FitRexColors.muted, fontSize: 12)),
              onTap: () {
                Navigator.pop(ctx);
                _openPickFromHistorySheet(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateTemplateSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final List<WorkoutExercise> picked = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Yeni Antrenman Şablonu',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Program Adı *',
                    hintText: 'Örn: Upper Body A',
                  ),
                ),
                const SizedBox(height: 12),
                if (picked.isNotEmpty) ...[
                  ...picked.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: FitRexColors.cardAlt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(e.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5))),
                              Text('${e.sets.length} set',
                                  style: const TextStyle(
                                      color: FitRexColors.gold, fontSize: 12)),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 6),
                ],
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegionsPickerPage(
                          store: store,
                          onExercisePicked: (ex) {
                            setModalState(() => picked.add(ex));
                          },
                          onExerciseRemoved: (ex) {
                            setModalState(() => picked.remove(ex));
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Bölgelerden Hareket Ekle'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: FitRexColors.gold,
                    side: const BorderSide(color: FitRexColors.border),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty || picked.isEmpty) {
                        return;
                      }
                      store.saveWorkoutTemplate(nameCtrl.text, picked);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: FitRexColors.green,
                          content: Text('Antrenman kaydedildi!'),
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
                    child: const Text('Kaydet ✓',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openPickFromHistorySheet(BuildContext context) {
    final last5 = store.lastFiveHistoryDays;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Geçmişten Antrenman Seç',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (last5.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Geçmişte kayıtlı antrenman yok.',
                    style: TextStyle(color: FitRexColors.muted)),
              )
            else
              ...last5.map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      tileColor: FitRexColors.cardAlt,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: FitRexColors.border)),
                      title: Text(h.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: Text(
                          '${h.items.length} hareket · ${h.volume}',
                          style: const TextStyle(
                              color: FitRexColors.muted, fontSize: 12)),
                      trailing: const Icon(Icons.bookmark_add_outlined,
                          color: FitRexColors.gold),
                      onTap: () {
                        store.saveHistoryToTemplates(h);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: FitRexColors.green,
                            content: Text('"${h.title}" kaydedildi!'),
                          ),
                        );
                      },
                    ),
                  )),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                'Son 5 antrenman görüntüleniyor',
                style: TextStyle(
                    color: FitRexColors.muted,
                    fontSize: 12,
                    fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openExerciseNoteDialog(
      BuildContext context, int exIndex, String name, String currentNote) {
    final ctrl = TextEditingController(text: currentNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: Text('$name · Not',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Örn: Sehpa 3. delik, kontrollü iniş...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal',
                style: TextStyle(color: FitRexColors.muted)),
          ),
          ElevatedButton(
            onPressed: () {
              store.updateExerciseNote(exIndex, ctrl.text);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.gold,
              foregroundColor: const Color(0xFF111317),
            ),
            child: const Text('Kaydet',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _openExerciseStatsSheet(BuildContext context, FitRexStore store,
      String name, ExerciseRecord rec) {
    final maxKgStr =
        rec.maxKg % 1 == 0 ? '${rec.maxKg.toInt()}' : '${rec.maxKg}';
    final est1RmStr = rec.bestEstimated1RM.toStringAsFixed(1);
    showModalBottomSheet(
      context: context,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'HAREKET İSTATİSTİĞİ & PR',
              style: TextStyle(
                color: FitRexColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(name,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ExerciseStatTile(
                    label: 'Max Ağırlık',
                    value: '$maxKgStr kg × ${rec.repsAtMaxKg}',
                    highlight: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ExerciseStatTile(
                    label: 'Tahmini 1RM',
                    value: '$est1RmStr kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ExerciseStatTile(
                    label: 'Toplam Set',
                    value: '${rec.totalSets}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ExerciseStatTile(
                    label: 'Son Antrenman',
                    value: rec.lastDateKey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatSec(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _openNoteDialog(BuildContext context, int ei, int si, String current) {
    final ctrl = TextEditingController(text: current);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set Notu Ekle',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Örn: Son tekrar zorladı, omuz rahat...',
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  store.updateSetNote(ei, si, ctrl.text);
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: FitRexColors.gold,
                  foregroundColor: const Color(0xFF111317),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Notu Kaydet',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void confirmAndFinishWorkout(
  BuildContext context,
  FitRexStore store,
  VoidCallback onFinished,
) {
  final done = store.completedSets;
  final total = store.totalSets;

  void doFinish() {
    final vol = store.finishWorkout();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: FitRexColors.green,
        content: Text('Antrenman bitti (${vol.round()} kg) ve Geçmişe kaydedildi!'),
      ),
    );
    onFinished();
  }

  if (done == 0) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: const Text('Tamamlanan Set Yok',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Henüz hiçbir seti (✓) onaylamadınız. Setleri tamamlamadan antrenman geçmişe kaydedilemez.',
          style: TextStyle(color: FitRexColors.muted, fontSize: 14),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.gold,
              foregroundColor: const Color(0xFF111317),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tamam',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return;
  }

  if (done < total) {
    final remaining = total - done;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitRexColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: FitRexColors.border),
        ),
        title: const Text('Tamamlanmamış Setler Var',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          '$remaining set henüz tamamlanmadı (✓). Sadece tamamladığın $done set ile antrenman bitirilsin mi?',
          style: const TextStyle(color: FitRexColors.muted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Geri Dön',
                style: TextStyle(color: FitRexColors.muted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              doFinish();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.gold,
              foregroundColor: const Color(0xFF111317),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tamamlananlarla Bitir',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return;
  }

  doFinish();
}

class _ExerciseStatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _ExerciseStatTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? FitRexColors.gold.withValues(alpha: 0.14)
            : FitRexColors.cardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight
              ? FitRexColors.gold.withValues(alpha: 0.4)
              : FitRexColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: FitRexColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: highlight ? FitRexColors.gold : FitRexColors.text,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRowWidget extends StatefulWidget {
  final int index;
  final WorkoutSet set;
  final String exerciseName;
  final String region;
  final bool isTimeBased;
  final String unitLabel;
  final double acknowledgedThreshold;
  final void Function(double threshold, double kg) onAcknowledgeThreshold;
  final ValueChanged<double> onKgChanged;
  final ValueChanged<int> onRepsChanged;
  final VoidCallback onToggleDone;
  final VoidCallback onOpenNote;
  final VoidCallback onCycleSetType;
  final bool isNewPr;

  const _SetRowWidget({
    super.key,
    required this.index,
    required this.set,
    required this.exerciseName,
    required this.region,
    required this.isTimeBased,
    required this.unitLabel,
    required this.acknowledgedThreshold,
    required this.onAcknowledgeThreshold,
    required this.onKgChanged,
    required this.onRepsChanged,
    required this.onToggleDone,
    required this.onOpenNote,
    required this.onCycleSetType,
    this.isNewPr = false,
  });

  @override
  State<_SetRowWidget> createState() => _SetRowWidgetState();
}

class _SetRowWidgetState extends State<_SetRowWidget> {
  late final TextEditingController _kgCtrl;
  late final TextEditingController _repCtrl;
  String? _errorMsg;
  bool _isExtremeWarn = false;
  double? _pendingSoftThreshold;
  double? _pendingSoftKg;

  @override
  void initState() {
    super.initState();
    final kgVal = widget.set.kg;
    _kgCtrl = TextEditingController(
        text: kgVal == kgVal.roundToDouble() ? '${kgVal.toInt()}' : '$kgVal');
    _repCtrl = TextEditingController(text: '${widget.set.reps}');
    _checkCurrentWeight(kgVal);
  }

  @override
  void didUpdateWidget(covariant _SetRowWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.acknowledgedThreshold != widget.acknowledgedThreshold) {
      final parsed = double.tryParse(_kgCtrl.text.replaceAll(',', '.'));
      if (parsed != null) {
        _checkCurrentWeight(parsed);
      }
    }
  }

  void _checkCurrentWeight(double kg) {
    final res = WorkoutValidator.checkKg(
      widget.exerciseName,
      widget.region,
      kg,
      acknowledgedThreshold: widget.acknowledgedThreshold,
    );
    if (res.status == WeightCheckStatus.ok) {
      _errorMsg = null;
      _isExtremeWarn = false;
      _pendingSoftThreshold = null;
      _pendingSoftKg = null;
    } else {
      _errorMsg = res.message;
      _isExtremeWarn = res.status == WeightCheckStatus.extremeWarn;
      _pendingSoftThreshold = res.thresholdTriggered;
      _pendingSoftKg = kg;
    }
  }

  @override
  void dispose() {
    _kgCtrl.dispose();
    _repCtrl.dispose();
    super.dispose();
  }

  String _setTypeShort(String t) {
    switch (t) {
      case 'warmup':
        return 'W';
      case 'drop':
        return 'D';
      case 'failure':
        return 'F';
      default:
        return 'N';
    }
  }

  Color _setTypeColor(String t) {
    switch (t) {
      case 'warmup':
        return const Color(0xFFF59E0B);
      case 'drop':
        return const Color(0xFF38BDF8);
      case 'failure':
        return const Color(0xFFEF4444);
      default:
        return FitRexColors.muted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.set;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: s.done
            ? const Color(0xFF172821)
            : FitRexColors.cardAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: s.done
              ? FitRexColors.green.withValues(alpha: 0.55)
              : FitRexColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: widget.onCycleSetType,
                child: Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _setTypeColor(s.setType).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color:
                            _setTypeColor(s.setType).withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    _setTypeShort(s.setType),
                    style: TextStyle(
                      color: _setTypeColor(s.setType),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Set ${widget.index + 1}',
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w700)),
                        if (widget.isNewPr) ...[
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: FitRexColors.gold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'PR',
                              style: TextStyle(
                                color: FitRexColors.gold,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text('Prev: ${s.prev}',
                        style: const TextStyle(
                            color: FitRexColors.muted, fontSize: 11)),
                  ],
                ),
              ),
              SizedBox(
                width: 54,
                child: TextField(
                  controller: _kgCtrl,
                  textAlign: TextAlign.center,
                  inputFormatters: [LeadingZeroStripFormatter()],
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    enabledBorder: _errorMsg != null
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                                color: FitRexColors.red, width: 1.5),
                          )
                        : null,
                  ),
                  onChanged: (v) {
                    final parsed = double.tryParse(v.replaceAll(',', '.'));
                    if (parsed == null) return;
                    final res = WorkoutValidator.checkKg(
                      widget.exerciseName,
                      widget.region,
                      parsed,
                      acknowledgedThreshold: widget.acknowledgedThreshold,
                    );
                    if (res.status == WeightCheckStatus.ok) {
                      setState(() {
                        _errorMsg = null;
                        _isExtremeWarn = false;
                        _pendingSoftThreshold = null;
                        _pendingSoftKg = null;
                      });
                      widget.onKgChanged(parsed);
                    } else {
                      setState(() {
                        _errorMsg = res.message;
                        _isExtremeWarn =
                            res.status == WeightCheckStatus.extremeWarn;
                        _pendingSoftThreshold = res.thresholdTriggered;
                        _pendingSoftKg = parsed;
                      });
                    }
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('kg',
                    style: TextStyle(
                        color: FitRexColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              SizedBox(
                width: 46,
                child: TextField(
                  controller: _repCtrl,
                  textAlign: TextAlign.center,
                  inputFormatters: [LeadingZeroStripFormatter()],
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    if (parsed == null) return;
                    final res = WorkoutValidator.validateReps(parsed,
                        isTimeBased: widget.isTimeBased);
                    setState(() => _errorMsg = res.message);
                    if (res.isValid) widget.onRepsChanged(parsed);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 6),
                child: Text(widget.unitLabel,
                    style: const TextStyle(
                        color: FitRexColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
              InkWell(
                onTap: widget.onOpenNote,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: FitRexColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: FitRexColors.border),
                  ),
                  child: const Icon(Icons.edit_note_rounded,
                      color: FitRexColors.gold, size: 18),
                ),
              ),
              const SizedBox(width: 5),
              InkWell(
                onTap: _errorMsg != null ? null : widget.onToggleDone,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _errorMsg != null
                        ? FitRexColors.cardAlt
                        : (s.done ? FitRexColors.green : FitRexColors.surface),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _errorMsg != null
                          ? FitRexColors.red
                          : (s.done ? FitRexColors.green : FitRexColors.border),
                    ),
                  ),
                  child: Icon(Icons.check_rounded,
                      color: _errorMsg != null
                          ? FitRexColors.muted
                          : (s.done ? Colors.white : FitRexColors.gold),
                      size: 18),
                ),
              ),
            ],
          ),
          if (_errorMsg != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text('⚠️ $_errorMsg',
                      style: TextStyle(
                          color: _isExtremeWarn
                              ? FitRexColors.red
                              : FitRexColors.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ),
                if (_pendingSoftThreshold != null && _pendingSoftKg != null)
                  TextButton(
                    onPressed: () {
                      final t = _pendingSoftThreshold!;
                      final k = _pendingSoftKg!;
                      setState(() {
                        _errorMsg = null;
                        _isExtremeWarn = false;
                        _pendingSoftThreshold = null;
                        _pendingSoftKg = null;
                      });
                      widget.onAcknowledgeThreshold(t, k);
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text('Evet, Doğru',
                        style: TextStyle(
                            color: _isExtremeWarn
                                ? FitRexColors.red
                                : FitRexColors.gold,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5)),
                  ),
              ],
            ),
          ],
          if (s.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('📝 ${s.note}',
                style: const TextStyle(color: Color(0xFFF4D08A), fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
