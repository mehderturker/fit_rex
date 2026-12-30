import 'package:flutter/material.dart';
import '../data/body_regions_data.dart';
import '../models/fit_rex_models.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/workout_validators.dart';
import '../widgets/exercise_animation_view.dart';
import '../widgets/swipe_to_reveal_delete.dart';

class RegionsPickerPage extends StatefulWidget {
  final FitRexStore store;
  final ValueChanged<WorkoutExercise>? onExercisePicked;
  final ValueChanged<WorkoutExercise>? onExerciseRemoved;
  final bool isBrowseOnly;

  const RegionsPickerPage({
    super.key,
    required this.store,
    this.onExercisePicked,
    this.onExerciseRemoved,
    this.isBrowseOnly = false,
  });

  @override
  State<RegionsPickerPage> createState() => _RegionsPickerPageState();
}

class _RegionsPickerPageState extends State<RegionsPickerPage> {
  String? _selectedRegionId;
  String _query = '';
  bool _advancedMode = false;
  String _selectedParentGroup = 'Tümü';
  final List<WorkoutExercise> _addedExercises = [];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final activeList = _advancedMode ? kAdvancedBodyRegions : kBodyRegions;
        final selectedRegion = _selectedRegionId == null
            ? null
            : activeList.firstWhere(
                (r) => r.id == _selectedRegionId,
                orElse: () => activeList.first,
              );

        return Scaffold(
          appBar: AppBar(
            backgroundColor: FitRexColors.bg,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: FitRexColors.gold,
              onPressed: () {
                if (_selectedRegionId != null) {
                  setState(() => _selectedRegionId = null);
                } else {
                  Navigator.pop(context);
                }
              },
            ),
            title: Text(
              selectedRegion == null
                  ? (widget.isBrowseOnly ? 'Hareket Kütüphanesi' : 'Bölgeler')
                  : selectedRegion.name,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
            actions: [
              if (!widget.isBrowseOnly)
                TextButton.icon(
                  onPressed: () => openCustomExerciseSheet(
                    context,
                    widget.store,
                    initialRegionId:
                        _advancedMode ? null : _selectedRegionId,
                    onExercisePicked: (ex) {
                      setState(() => _addedExercises.add(ex));
                      widget.onExercisePicked?.call(ex);
                    },
                  ),
                  icon: const Icon(Icons.add_rounded,
                      size: 18, color: FitRexColors.gold),
                  label: const Text('Özel Hareket',
                      style: TextStyle(
                          color: FitRexColors.gold,
                          fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide =
                  !widget.isBrowseOnly && constraints.maxWidth >= 760;
              final leftContent = selectedRegion != null
                  ? _buildRegionDetail(selectedRegion)
                  : _buildRegionsList();

              if (isWide) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 3, child: leftContent),
                        Container(
                          width: 1,
                          color: FitRexColors.border,
                        ),
                        Expanded(
                          flex: 2,
                          child: _buildAddedSidePanel(context),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: leftContent,
                ),
              );
            },
          ),
          bottomNavigationBar: (!widget.isBrowseOnly &&
                  MediaQuery.of(context).size.width < 760)
              ? _buildMobileBottomBar(context)
              : null,
        );
      },
    );
  }

  void _removeAddedExercise(int index) {
    final ex = _addedExercises[index];
    setState(() => _addedExercises.removeAt(index));
    if (widget.onExerciseRemoved != null) {
      widget.onExerciseRemoved!(ex);
    } else if (widget.onExercisePicked == null) {
      final idx = widget.store.exercises.lastIndexWhere((e) => e.name == ex.name);
      if (idx != -1) widget.store.removeExercise(idx);
    }
  }

  Widget _buildAddedSidePanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'EKLENEN HAREKETLER',
                style: TextStyle(
                  color: FitRexColors.gold,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: FitRexColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${_addedExercises.length}',
                  style: const TextStyle(
                      color: FitRexColors.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _addedExercises.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: FitRexColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: FitRexColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'Soldan bölge ve hareket seçtikçe burada listelenir.',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(color: FitRexColors.muted, fontSize: 13),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _addedExercises.length,
                    itemBuilder: (_, idx) {
                      final ex = _addedExercises[idx];
                      final unit = ex.isTimeBased ? 'sn' : 'tkr';
                      final first = ex.sets.first;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: FitRexColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: FitRexColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ex.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${ex.sets.length} set × ${first.reps} $unit',
                                    style: const TextStyle(
                                        color: FitRexColors.gold,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _removeAddedExercise(idx),
                              icon: const Icon(Icons.close_rounded,
                                  size: 17, color: Color(0xFFFF8E95)),
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Çıkar',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check_rounded, size: 19),
              label: Text(
                _addedExercises.isEmpty
                    ? 'Geri Dön'
                    : 'Seçimi Tamamla (${_addedExercises.length})',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14.5),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: FitRexColors.gold,
                foregroundColor: const Color(0xFF111317),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: FitRexColors.card,
        border: Border(top: BorderSide(color: FitRexColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openAddedSummarySheet(context),
                icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                label: Text('Eklenen (${_addedExercises.length})',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13.5)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FitRexColors.gold,
                  side: const BorderSide(color: FitRexColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  _addedExercises.isEmpty
                      ? 'Geri Dön'
                      : 'Tamamla (${_addedExercises.length})',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: FitRexColors.gold,
                  foregroundColor: const Color(0xFF111317),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddedSummarySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Eklenen Hareketler (${_addedExercises.length})',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (_addedExercises.isEmpty)
                const Text('Henüz hareket eklenmedi.',
                    style: TextStyle(color: FitRexColors.muted))
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _addedExercises.length,
                    itemBuilder: (_, idx) {
                      final ex = _addedExercises[idx];
                      final unit = ex.isTimeBased ? 'sn' : 'tkr';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ex.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Text(
                            '${ex.sets.length} set × ${ex.sets.first.reps} $unit',
                            style: const TextStyle(
                                color: FitRexColors.gold, fontSize: 12)),
                        trailing: IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Color(0xFFFF8E95)),
                          onPressed: () {
                            _removeAddedExercise(idx);
                            setModalState(() {});
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegionsList() {
    const parentGroups = [
      'Tümü',
      'Göğüs',
      'Sırt',
      'Omuz',
      'Ön Kol (Biceps)',
      'Arka Kol (Triceps)',
      'Bacak',
      'Karın',
    ];
    final activeList = _advancedMode ? kAdvancedBodyRegions : kBodyRegions;
    final filtered = activeList.where((r) {
      if (_advancedMode &&
          _selectedParentGroup != 'Tümü' &&
          r.parentGroup != _selectedParentGroup) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      final list = _advancedMode
          ? r.exercises
          : widget.store.exercisesForRegion(r.id);
      return r.name.toLowerCase().contains(q) ||
          r.parentGroup.toLowerCase().contains(q) ||
          list.any((e) => e.name.toLowerCase().contains(q));
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.isBrowseOnly
                    ? 'Bölgelere tıklayarak hareketleri inceleyebilirsin.'
                    : 'Bölge seçip hareketi set, tekrar ve kilo ile ekle.',
                style: const TextStyle(color: FitRexColors.muted, fontSize: 12.5),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: FitRexColors.cardAlt,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: FitRexColors.border),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModePill(
                    label: 'Standart',
                    active: !_advancedMode,
                    onTap: () => setState(() {
                      _advancedMode = false;
                      _selectedParentGroup = 'Tümü';
                      _selectedRegionId = null;
                    }),
                  ),
                  _ModePill(
                    label: 'Gelişmiş',
                    active: _advancedMode,
                    onTap: () => setState(() {
                      _advancedMode = true;
                      _selectedParentGroup = 'Tümü';
                      _selectedRegionId = null;
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search, color: FitRexColors.muted, size: 20),
            hintText: 'Search region or exercise (Bench, Squat...)',
          ),
        ),
        const SizedBox(height: 12),
        if (_advancedMode) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: parentGroups.map((group) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _ModePill(
                    label: group,
                    active: _selectedParentGroup == group,
                    onTap: () => setState(() => _selectedParentGroup = group),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'Aramanıza uygun bölge veya hareket bulunamadı.',
                style: TextStyle(color: FitRexColors.muted, fontSize: 13),
              ),
            ),
          ),
        ..._buildGroupedRegionCards(filtered),
      ],
    );
  }

  List<Widget> _buildGroupedRegionCards(List<BodyRegion> regions) {
    final items = <Widget>[];
    String? currentGroup;
    for (final region in regions) {
      if (_advancedMode &&
          region.parentGroup.isNotEmpty &&
          region.parentGroup != currentGroup) {
        currentGroup = region.parentGroup;
        final groupCount =
            regions.where((r) => r.parentGroup == currentGroup).length;
        items.add(
          Padding(
            padding: EdgeInsets.only(top: items.isEmpty ? 2 : 10, bottom: 8),
            child: Text(
              '${currentGroup.toUpperCase()} · $groupCount ALT BÖLGE',
              style: const TextStyle(
                color: FitRexColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
              ),
            ),
          ),
        );
      }
      final count = _advancedMode
          ? region.exercises.length
          : widget.store.exercisesForRegion(region.id).length;
      items.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _selectedRegionId = region.id),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: FitRexColors.cardAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: FitRexColors.border),
                      ),
                      alignment: Alignment.center,
                      child:
                          Text(region.emoji, style: const TextStyle(fontSize: 21)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(region.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(region.subtitle,
                              style: const TextStyle(
                                  color: FitRexColors.muted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: FitRexColors.gold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '$count hareket',
                        style: const TextStyle(
                          color: FitRexColors.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right_rounded,
                        color: FitRexColors.muted),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return items;
  }

  Widget _buildRegionDetail(BodyRegion region) {
    final exercises = List<RegionExercise>.from(
      _advancedMode
          ? region.exercises
          : widget.store.exercisesForRegion(region.id),
    )..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (_advancedMode)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FitRexColors.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: FitRexColors.gold.withValues(alpha: 0.45)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(region.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ANATOMİK ODAK: ${region.name.toUpperCase()}',
                        style: const TextStyle(
                          color: FitRexColors.gold,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        region.subtitle,
                        style: const TextStyle(
                          color: FitRexColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ...exercises.map((ex) {
          final card = Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(ex.name,
                                  style: const TextStyle(
                                      fontSize: 15, fontWeight: FontWeight.w700)),
                            ),
                            if (ex.isCustom)
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: FitRexColors.gold.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text('Özel',
                                    style: TextStyle(
                                        color: FitRexColors.gold,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (hasExactExerciseAnimation(ex.name)) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Nasıl Yapılır?',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showExerciseDemoSheet(
                        context,
                        name: ex.name,
                        region: region.name,
                        meta: '${region.name} · ${ex.equipment}',
                      ),
                      icon: const Icon(Icons.play_circle_outline_rounded,
                          color: FitRexColors.gold, size: 22),
                    ),
                  ],
                  if (!widget.isBrowseOnly) ...[
                    const SizedBox(width: 4),
                    ElevatedButton(
                      onPressed: () => _openPickSheet(region, ex),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FitRexColors.gold,
                        foregroundColor: const Color(0xFF111317),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('+ Seç',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ],
                ],
              ),
            ),
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ex.isCustom
                ? SwipeToRevealDelete(
                    onDelete: () {
                      widget.store.deleteCustomExercise(ex);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: FitRexColors.cardAlt,
                          content: Text('${ex.name} silindi.'),
                        ),
                      );
                    },
                    child: card,
                  )
                : card,
          );
        }),
      ],
    );
  }

  void _openPickSheet(BodyRegion region, RegionExercise ex) {
    final setsCtrl = TextEditingController();
    final repsCtrl = TextEditingController();
    final kgCtrl = TextEditingController();
    final List<TextEditingController> perSetKgCtrls = [];
    final List<TextEditingController> perSetRepsCtrls = [];
    final Set<int> customKgIndices = {};
    final Set<int> customRepsIndices = {};
    String? sheetError;

    void syncPerSetCount(int count) {
      final target = count.clamp(0, 12);
      while (perSetKgCtrls.length < target) {
        perSetKgCtrls.add(TextEditingController(text: kgCtrl.text.trim()));
        perSetRepsCtrls.add(TextEditingController(text: repsCtrl.text.trim()));
      }
      while (perSetKgCtrls.length > target) {
        final idx = perSetKgCtrls.length - 1;
        perSetKgCtrls.removeLast().dispose();
        perSetRepsCtrls.removeLast().dispose();
        customKgIndices.remove(idx);
        customRepsIndices.remove(idx);
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(region.name.toUpperCase(),
                    style: const TextStyle(
                        color: FitRexColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2)),
                const SizedBox(height: 2),
                Text(ex.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                if (hasExactExerciseAnimation(ex.name)) ...[
                  const SizedBox(height: 10),
                  ExerciseAnimationView(
                    exerciseName: ex.name,
                    region: region.name,
                    height: 118,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsCtrl,
                        inputFormatters: [LeadingZeroStripFormatter()],
                        keyboardType: TextInputType.number,
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim()) ?? 0;
                          setModalState(() {
                            syncPerSetCount(parsed);
                            sheetError = null;
                          });
                        },
                        decoration: const InputDecoration(
                            labelText: 'Set Sayısı *', hintText: 'Örn: 3'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: repsCtrl,
                        inputFormatters: [LeadingZeroStripFormatter()],
                        keyboardType: TextInputType.number,
                        onChanged: (v) {
                          setModalState(() {
                            for (int i = 0; i < perSetRepsCtrls.length; i++) {
                              if (!customRepsIndices.contains(i)) {
                                perSetRepsCtrls[i].text = v.trim();
                              }
                            }
                            sheetError = null;
                          });
                        },
                        decoration: InputDecoration(
                            labelText:
                                ex.isTimeBased ? 'Süre (sn) *' : 'Tekrar *',
                            hintText: ex.isTimeBased ? 'Örn: 60' : 'Örn: 10'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: kgCtrl,
                        inputFormatters: [LeadingZeroStripFormatter()],
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (v) {
                          setModalState(() {
                            for (int i = 0; i < perSetKgCtrls.length; i++) {
                              if (!customKgIndices.contains(i)) {
                                perSetKgCtrls[i].text = v.trim();
                              }
                            }
                          });
                        },
                        decoration: const InputDecoration(
                            labelText: 'Ağırlık (kg)', hintText: 'Örn: 20'),
                      ),
                    ),
                  ],
                ),
                if (perSetKgCtrls.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'SET BAZLI KİLO & TEKRAR (İSTEĞE BAĞLI FARKLI GİRİN)',
                    style: TextStyle(
                      color: FitRexColors.muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(perSetKgCtrls.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 48,
                            child: Text(
                              '${i + 1}. Set',
                              style: const TextStyle(
                                color: FitRexColors.gold,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: perSetKgCtrls[i],
                              inputFormatters: [LeadingZeroStripFormatter()],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (_) => customKgIndices.add(i),
                              style: const TextStyle(
                                  fontSize: 13, fontFamily: 'monospace'),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                hintText: '0',
                                suffixText: 'kg',
                                suffixStyle: TextStyle(
                                    color: FitRexColors.muted, fontSize: 11.5),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: perSetRepsCtrls[i],
                              inputFormatters: [LeadingZeroStripFormatter()],
                              keyboardType: TextInputType.number,
                              onChanged: (_) => customRepsIndices.add(i),
                              style: const TextStyle(
                                  fontSize: 13, fontFamily: 'monospace'),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                hintText: ex.isTimeBased ? '60' : '10',
                                suffixText: ex.isTimeBased ? 'sn' : 'tekrar',
                                suffixStyle: const TextStyle(
                                    color: FitRexColors.muted, fontSize: 11.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                if (sheetError != null) ...[
                  const SizedBox(height: 10),
                  Text('⚠️ $sheetError',
                      style: const TextStyle(
                          color: FitRexColors.red,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final sets = int.tryParse(setsCtrl.text.trim());
                      final defaultReps = int.tryParse(repsCtrl.text.trim());
                      if (sets == null || sets < 1) {
                        setModalState(() =>
                            sheetError = 'Lütfen geçerli bir set sayısı girin.');
                        return;
                      }
                      final setCheck = WorkoutValidator.validateSets(sets);
                      if (!setCheck.isValid) {
                        setModalState(() => sheetError = setCheck.message);
                        return;
                      }
                      final defaultKg = double.tryParse(
                              kgCtrl.text.replaceAll(',', '.').trim()) ??
                          0;
                      final unit = ex.isTimeBased ? 'sn' : 'tkr';
                      final List<WorkoutSet> builtSets = [];

                      for (int i = 0; i < sets; i++) {
                        final rowKgText = i < perSetKgCtrls.length
                            ? perSetKgCtrls[i].text.trim()
                            : '';
                        final rowRepsText = i < perSetRepsCtrls.length
                            ? perSetRepsCtrls[i].text.trim()
                            : '';
                        final rowKg = rowKgText.isEmpty
                            ? defaultKg
                            : (double.tryParse(rowKgText.replaceAll(',', '.')) ??
                                defaultKg);
                        final rowReps = rowRepsText.isEmpty
                            ? defaultReps
                            : int.tryParse(rowRepsText);

                        if (rowReps == null || rowReps < 1) {
                          setModalState(() => sheetError =
                              'Lütfen ${i + 1}. set için tekrar/süre değerini girin.');
                          return;
                        }
                        final repCheck = WorkoutValidator.validateReps(rowReps,
                            isTimeBased: ex.isTimeBased);
                        if (!repCheck.isValid) {
                          setModalState(() => sheetError = repCheck.message);
                          return;
                        }
                        final kgLabel = rowKg == rowKg.roundToDouble()
                            ? rowKg.toInt().toString()
                            : rowKg.toString();
                        builtSets.add(WorkoutSet(
                          prev: '$kgLabel kg × $rowReps $unit',
                          kg: rowKg,
                          reps: rowReps,
                        ));
                      }

                      final pickedEx = WorkoutExercise(
                        name: ex.name,
                        region: region.name,
                        meta: '${region.name} · ${ex.equipment}',
                        isTimeBased: ex.isTimeBased,
                        sets: builtSets,
                      );
                      if (widget.onExercisePicked != null) {
                        widget.onExercisePicked!(pickedEx);
                      } else {
                        widget.store.addExercise(
                          name: ex.name,
                          region: region.name,
                          meta: '${region.name} · ${ex.equipment}',
                          setCount: sets,
                          reps: builtSets.first.reps,
                          kg: builtSets.first.kg,
                          isTimeBased: ex.isTimeBased,
                          customSets: builtSets,
                        );
                      }
                      setState(() => _addedExercises.add(pickedEx));
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FitRexColors.gold,
                      foregroundColor: const Color(0xFF111317),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Antrenmana Ekle +',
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
}

void openCustomExerciseSheet(
  BuildContext context,
  FitRexStore store, {
  String? initialRegionId,
  ValueChanged<WorkoutExercise>? onExercisePicked,
}) {
  final nameCtrl = TextEditingController();
  final setsCtrl = TextEditingController();
  final repsCtrl = TextEditingController();
  final kgCtrl = TextEditingController();
  String selectedRegionId = initialRegionId ?? kBodyRegions.first.id;
  bool isTimeBased = false;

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
              const Text('Özel Hareket Ekle',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              const Text(
                'Seçtiğin bölgeye kalıcı olarak eklenir ve antrenmana dahil edilir.',
                style: TextStyle(color: FitRexColors.muted, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedRegionId,
                dropdownColor: FitRexColors.cardAlt,
                decoration: const InputDecoration(labelText: 'Çalışma Bölgesi *'),
                items: kBodyRegions
                    .map((r) => DropdownMenuItem(
                          value: r.id,
                          child: Text('${r.emoji} ${r.name}'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => selectedRegionId = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Exercise Name *',
                  hintText: 'Örn: Cable Chest Fly',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: setsCtrl,
                      inputFormatters: [LeadingZeroStripFormatter()],
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Set *', hintText: 'Örn: 3'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: repsCtrl,
                      inputFormatters: [LeadingZeroStripFormatter()],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: isTimeBased ? 'Süre (sn) *' : 'Tekrar *',
                          hintText: isTimeBased ? 'Örn: 60' : 'Örn: 10'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: kgCtrl,
                      inputFormatters: [LeadingZeroStripFormatter()],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'Kilo (kg)', hintText: 'Örn: 20'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: FitRexColors.gold,
                title: const Text('Süre bazlı hareket (saniye)',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                value: isTimeBased,
                onChanged: (v) {
                  setModalState(() {
                    isTimeBased = v;
                  });
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final sets = int.tryParse(setsCtrl.text.trim());
                    final reps = int.tryParse(repsCtrl.text.trim());
                    if (name.isEmpty ||
                        sets == null ||
                        sets < 1 ||
                        reps == null ||
                        reps < 1) {
                      return;
                    }
                    final region = kBodyRegions.firstWhere((r) => r.id == selectedRegionId);
                    final kg =
                        double.tryParse(kgCtrl.text.replaceAll(',', '.').trim()) ??
                            0;

                    final setCheck = WorkoutValidator.validateSets(sets);
                    final repCheck = WorkoutValidator.validateReps(reps,
                        isTimeBased: isTimeBased);
                    final err = !setCheck.isValid
                        ? setCheck.message
                        : !repCheck.isValid
                            ? repCheck.message
                            : null;
                    if (err != null) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: FitRexColors.red,
                          content: Text('⚠️ $err'),
                        ),
                      );
                      return;
                    }

                    store.addCustomExerciseToLibrary(
                      regionId: region.id,
                      regionName: region.name,
                      name: name,
                      setCount: sets,
                      reps: reps,
                      kg: kg,
                      isTimeBased: isTimeBased,
                      alsoAddToActiveWorkout: onExercisePicked == null,
                    );

                    if (onExercisePicked != null) {
                      onExercisePicked(WorkoutExercise(
                        name: name,
                        region: region.name,
                        meta: '${region.name} · Custom',
                        isTimeBased: isTimeBased,
                        sets: List.generate(
                          sets,
                          (_) => WorkoutSet(
                            prev: '${kg == kg.roundToDouble() ? kg.toInt() : kg} kg × $reps ${isTimeBased ? 'sn' : 'tkr'}',
                            kg: kg,
                            reps: reps,
                          ),
                        ),
                      ));
                    }

                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: FitRexColors.green,
                        content: Text('$name (${region.name}) kütüphaneye eklendi!'),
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
                  child: const Text('Kaydet ve Ekle +',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? FitRexColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF111317) : FitRexColors.muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
