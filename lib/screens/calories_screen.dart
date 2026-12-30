import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/body_regions_data.dart';
import '../models/fit_rex_models.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils_tr.dart';

class CaloriesScreen extends StatefulWidget {
  final FitRexStore store;

  const CaloriesScreen({super.key, required this.store});

  @override
  State<CaloriesScreen> createState() => _CaloriesScreenState();
}

class _CaloriesScreenState extends State<CaloriesScreen> {
  final Set<int> _expandedMealIndices = {};

  FitRexStore get store => widget.store;

  void _openEditMealSheet(BuildContext context, int index, MealEntry meal) {
    _openMealEditorSheet(
      context,
      title: 'Öğünü Düzenle',
      initial: meal,
      onSave: (updated) => store.updateMealAt(index, updated),
    );
  }

  void _openEditRoutineMealSheet(
      BuildContext context, int index, MealEntry meal) {
    _openMealEditorSheet(
      context,
      title: 'Rutin Öğünü Düzenle',
      initial: meal,
      onSave: (updated) => store.updateRoutineMealAt(index, updated),
    );
  }

  void _openMealEditorSheet(
    BuildContext context, {
    required String title,
    required MealEntry initial,
    required ValueChanged<MealEntry> onSave,
  }) {
    final nameCtrl = TextEditingController(text: initial.name);
    final kcalCtrl = TextEditingController(text: '${initial.kcal}');
    final pCtrl = TextEditingController(text: '${initial.protein}');
    final cCtrl = TextEditingController(text: '${initial.carbs}');
    final fCtrl = TextEditingController(text: '${initial.fat}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Öğün Adı'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Kalori (kcal)'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: pCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Protein (g)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: cCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Karb (g)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: fCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yağ (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final p = int.tryParse(pCtrl.text.trim()) ?? initial.protein;
                    final c = int.tryParse(cCtrl.text.trim()) ?? initial.carbs;
                    final f = int.tryParse(fCtrl.text.trim()) ?? initial.fat;
                    final kcal = int.tryParse(kcalCtrl.text.trim()) ??
                        ((p * 4) + (c * 4) + (f * 9));
                    onSave(
                      MealEntry(
                        name: name,
                        kcal: kcal,
                        protein: p,
                        carbs: c,
                        fat: f,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FitRexColors.gold,
                    foregroundColor: const Color(0xFF111317),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kcal = store.totalKcal;
    final ratio = (kcal / store.kcalGoal).clamp(0.0, 1.0);
    final rem = (store.kcalGoal - kcal).clamp(0, 99999);
    final over = (kcal - store.kcalGoal).clamp(0, 99999);
    final progressColor = calorieProgressColor(kcal, store.kcalGoal);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'BESLENME GÜNLÜĞÜ',
          style: TextStyle(
            color: FitRexColors.gold,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 2),
        const Text('Kalori & Makro Takibi',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        Text(DateUtilsTr.formatDayMonthWeekday(DateTime.now()),
            style: const TextStyle(color: FitRexColors.muted, fontSize: 13)),
        const SizedBox(height: 12),

        // Kalori Halkası
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _CalorieHistoryPillButton(
                      count: store.calorieHistory.length,
                      onTap: () => showCalorieHistorySheet(context, store),
                    ),
                    _EditGoalsPencilButton(
                      onTap: () => _openEditGoalsSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 164,
                  height: 164,
                  child: CustomPaint(
                    painter: _CalorieRingPainter(
                      ratio: ratio,
                      color: progressColor,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$kcal',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const Text('alınan kcal',
                              style: TextStyle(
                                  color: FitRexColors.muted, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(
                            'Hedef: ${store.kcalGoal} kcal',
                            style: const TextStyle(
                              color: FitRexColors.gold,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  over > 0
                      ? 'Günlük sınır $over kcal aşıldı!'
                      : rem == 0
                          ? 'Günlük kalori sınırına ulaşıldı ✓'
                          : rem <= 400
                              ? 'Son $rem kcal kaldı'
                              : '$rem kcal daha alabilirsiniz',
                  style: TextStyle(
                      color: progressColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: FitRexColors.border),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Bugünkü Öğünler',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    Text(
                      '${store.meals.length} kayıt',
                      style: const TextStyle(
                          color: FitRexColors.muted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (store.meals.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Bugün henüz öğün eklenmedi.',
                        style:
                            TextStyle(color: FitRexColors.muted, fontSize: 12.5),
                      ),
                    ),
                  )
                else
                  ...List.generate(store.meals.length, (i) {
                    final m = store.meals[i];
                    final isExpanded = _expandedMealIndices.contains(i);
                    return Column(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() {
                            if (isExpanded) {
                              _expandedMealIndices.remove(i);
                            } else {
                              _expandedMealIndices.add(i);
                            }
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 7, horizontal: 2),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    m.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${m.kcal} kcal',
                                  style: const TextStyle(
                                    color: FitRexColors.gold,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: FitRexColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isExpanded)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: FitRexColors.cardAlt,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: FitRexColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'P: ${m.protein}g  ·  K: ${m.carbs}g  ·  Y: ${m.fat}g',
                                    style: const TextStyle(
                                      color: FitRexColors.muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () => _openEditMealSheet(context, i, m),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.edit_outlined,
                                          size: 15,
                                          color: FitRexColors.gold,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Düzenle',
                                          style: TextStyle(
                                            color: FitRexColors.gold,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  borderRadius: BorderRadius.circular(6),
                                  onTap: () {
                                    setState(() {
                                      _expandedMealIndices.remove(i);
                                      store.removeMealAt(i);
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 3),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          size: 15,
                                          color: Color(0xFFFF8E95),
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Sil',
                                          style: TextStyle(
                                            color: Color(0xFFFF8E95),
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
                          ),
                        if (i < store.meals.length - 1)
                          const Divider(height: 1, color: FitRexColors.border),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Makro Kartları
        Row(
          children: [
            _MacroCard(label: 'Protein', val: '${store.totalProtein}g', goal: 'Hedef ${store.pGoal}g'),
            const SizedBox(width: 8),
            _MacroCard(label: 'Karb', val: '${store.totalCarbs}g', goal: 'Hedef ${store.cGoal}g'),
            const SizedBox(width: 8),
            _MacroCard(label: 'Yağ', val: '${store.totalFat}g', goal: 'Hedef ${store.fGoal}g'),
          ],
        ),
        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _openAddMealSheet(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: FitRexColors.gold,
              foregroundColor: const Color(0xFF111317),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Tek Tıkla Öğün Ekle +',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
        const SizedBox(height: 14),

        // Rutin Öğünlerim
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RUTİN ÖĞÜNLERİM',
                            style: TextStyle(
                              color: FitRexColors.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Sık tükettiğin öğünleri tek dokunuşla ekle',
                            style: TextStyle(
                                color: FitRexColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openAddRoutineMealSheet(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: FitRexColors.cardAlt,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: FitRexColors.border),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded,
                                size: 15, color: FitRexColors.gold),
                            SizedBox(width: 4),
                            Text(
                              'Rutin Ekle',
                              style: TextStyle(
                                color: FitRexColors.text,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (store.routineMeals.isEmpty)
                  const Text(
                    'Henüz rutin öğün eklemediniz. "Rutin Ekle" ile örneğin "6 Haşlanmış Yumurta" ekleyebilirsiniz.',
                    style: TextStyle(color: FitRexColors.muted, fontSize: 12.5),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(store.routineMeals.length, (i) {
                      final rm = store.routineMeals[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          store.addMeal(rm);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              backgroundColor: FitRexColors.cardAlt,
                              content: Text(
                                '${rm.name} eklendi (+${rm.kcal} kcal)',
                                style:
                                    const TextStyle(color: FitRexColors.text),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 11, vertical: 8),
                          decoration: BoxDecoration(
                            color: FitRexColors.cardAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: FitRexColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    rm.name,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    '${rm.kcal} kcal · ${rm.protein}g P',
                                    style: const TextStyle(
                                        color: FitRexColors.gold,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () =>
                                    _openEditRoutineMealSheet(context, i, rm),
                                child: const Padding(
                                  padding: EdgeInsets.all(3),
                                  child: Icon(Icons.edit_outlined,
                                      size: 14, color: FitRexColors.gold),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () => store.removeRoutineMealAt(i),
                                child: const Padding(
                                  padding: EdgeInsets.all(3),
                                  child: Icon(Icons.close_rounded,
                                      size: 14, color: FitRexColors.muted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openEditGoalsSheet(BuildContext context) {
    final kcalCtrl = TextEditingController(text: '${store.baseKcalGoal}');
    final pCtrl = TextEditingController(text: '${store.basePGoal}');
    final cCtrl = TextEditingController(text: '${store.baseCGoal}');
    final fCtrl = TextEditingController(text: '${store.baseFGoal}');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final p = int.tryParse(pCtrl.text.trim()) ?? 0;
          final c = int.tryParse(cCtrl.text.trim()) ?? 0;
          final f = int.tryParse(fCtrl.text.trim()) ?? 0;
          final macroKcal = p * 4 + c * 4 + f * 9;

          void applyPreset(int kcal, int pr, int ca, int fa) {
            setSheetState(() {
              kcalCtrl.text = '$kcal';
              pCtrl.text = '$pr';
              cCtrl.text = '$ca';
              fCtrl.text = '$fa';
            });
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
                18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Günlük Kalori & Makro Hedefleri',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kendi hedefinize göre günlük kalori ve makro sınırlarını düzenleyin.',
                    style: TextStyle(color: FitRexColors.muted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _GoalPresetChip(
                        label: 'Definasyon (1900)',
                        onTap: () => applyPreset(1900, 155, 185, 60),
                      ),
                      _GoalPresetChip(
                        label: 'Denge (2400)',
                        onTap: () => applyPreset(2400, 160, 260, 80),
                      ),
                      _GoalPresetChip(
                        label: 'Hacim (2900)',
                        onTap: () => applyPreset(2900, 180, 355, 85),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: kcalCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setSheetState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Günlük Kalori Hedefi (kcal)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setSheetState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'Protein (g)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: cCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setSheetState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'Karb (g)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: fCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setSheetState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'Yağ (g)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Makrolardan hesaplanan enerji: $macroKcal kcal',
                    style: const TextStyle(
                        color: FitRexColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final kcalVal = int.tryParse(kcalCtrl.text.trim()) ??
                            (macroKcal > 0 ? macroKcal : store.baseKcalGoal);
                        final pVal =
                            int.tryParse(pCtrl.text.trim()) ?? store.basePGoal;
                        final cVal =
                            int.tryParse(cCtrl.text.trim()) ?? store.baseCGoal;
                        final fVal =
                            int.tryParse(fCtrl.text.trim()) ?? store.baseFGoal;

                        store.updateNutritionGoals(
                          kcal: kcalVal,
                          protein: pVal,
                          carbs: cVal,
                          fat: fVal,
                        );
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FitRexColors.gold,
                        foregroundColor: const Color(0xFF111317),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        'Hedefleri Kaydet',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openAddRoutineMealSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final fCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Yeni Rutin Öğün Ekle',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text(
                'Sık tükettiğin öğünleri kaydet, tek tıkla günlüğüne ekle.',
                style: TextStyle(color: FitRexColors.muted, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    hintText: 'Örn: 6 Haşlanmış Yumurta'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kalori (kcal) · boşsa makrolardan hesaplanır',
                  hintText: '450',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: pCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Protein (g)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: cCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Karb (g)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: fCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yağ (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final pIn = int.tryParse(pCtrl.text.trim());
                    final cIn = int.tryParse(cCtrl.text.trim());
                    final fIn = int.tryParse(fCtrl.text.trim());
                    final kcalIn = int.tryParse(kcalCtrl.text.trim());

                    int p = pIn ?? 0;
                    int c = cIn ?? 0;
                    int f = fIn ?? 0;
                    final int kcal = (kcalIn != null && kcalIn > 0)
                        ? kcalIn
                        : (p * 4 + c * 4 + f * 9);

                    if (name.isEmpty || kcal <= 0) return;

                    if (pIn == null && cIn == null && fIn == null) {
                      p = (kcal * 0.22 / 4).round();
                      c = ((kcal - p * 4) * 0.65 / 4).round().clamp(0, 9999);
                      f = ((kcal - p * 4 - c * 4) / 9).round().clamp(0, 9999);
                    }

                    store.addRoutineMeal(MealEntry(
                        name: name, kcal: kcal, protein: p, carbs: c, fat: f));
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FitRexColors.gold,
                    foregroundColor: const Color(0xFF111317),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Rutine Kaydet +',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAddMealSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final kcalCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final cCtrl = TextEditingController();
    final fCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FitRexColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Öğün & Besin Değerleri Ekle',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: FitRexColors.cardAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: FitRexColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Özel Yemek / Kalori Girişi',
                        style: TextStyle(
                            color: FitRexColors.gold,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                          hintText: 'Yemek adı (Örn: Mercimek Çorbası)'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: kcalCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Kalori (kcal) · boşsa makrolardan hesaplanır',
                        hintText: '320',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: pCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Protein (g)'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: cCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Karb (g)'),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            controller: fCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Yağ (g)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final name = nameCtrl.text.trim();
                          final pIn = int.tryParse(pCtrl.text.trim());
                          final cIn = int.tryParse(cCtrl.text.trim());
                          final fIn = int.tryParse(fCtrl.text.trim());
                          final kcalIn = int.tryParse(kcalCtrl.text.trim());

                          int p = pIn ?? 0;
                          int c = cIn ?? 0;
                          int f = fIn ?? 0;
                          final int kcal =
                              (kcalIn != null && kcalIn > 0) ? kcalIn : (p * 4 + c * 4 + f * 9);

                          if (name.isEmpty || kcal <= 0) return;

                          if (pIn == null && cIn == null && fIn == null) {
                            p = (kcal * 0.22 / 4).round();
                            c = ((kcal - p * 4) * 0.65 / 4).round().clamp(0, 9999);
                            f = ((kcal - p * 4 - c * 4) / 9).round().clamp(0, 9999);
                          }

                          store.addMeal(MealEntry(
                              name: name, kcal: kcal, protein: p, carbs: c, fat: f));
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FitRexColors.gold,
                          foregroundColor: const Color(0xFF111317),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Özel Öğünü Ekle +',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Veya Tek Tıkla Türk Mutfağı Şablonları:',
                  style: TextStyle(
                      color: FitRexColors.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              ...kMealTemplates.map((m) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        store.addMeal(m);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: FitRexColors.cardAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: FitRexColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.name,
                                      style: const TextStyle(
                                          fontSize: 13.5, fontWeight: FontWeight.w700)),
                                  Text(
                                      '${m.protein}g Protein · ${m.carbs}g Karb · ${m.fat}g Yağ',
                                      style: const TextStyle(
                                          color: FitRexColors.muted, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text('${m.kcal} kcal',
                                style: const TextStyle(
                                    color: FitRexColors.gold,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final String val;
  final String goal;
  const _MacroCard({required this.label, required this.val, required this.goal});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: FitRexColors.muted, fontSize: 12)),
              const SizedBox(height: 2),
              Text(val,
                  style: const TextStyle(
                      color: FitRexColors.gold,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'monospace')),
              Text(goal,
                  style: const TextStyle(color: FitRexColors.muted, fontSize: 11.5)),
            ],
          ),
        ),
      ),
    );
  }
}

Color calorieProgressColor(int kcal, int goal) {
  if (kcal > goal) return FitRexColors.red;
  if (goal - kcal <= 400) return FitRexColors.gold;
  return FitRexColors.green;
}

class _CalorieRingPainter extends CustomPainter {
  final double ratio;
  final Color color;
  const _CalorieRingPainter({required this.ratio, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final bgPaint = Paint()
      ..color = FitRexColors.cardAlt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ratio,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) =>
      oldDelegate.ratio != ratio || oldDelegate.color != color;
}

class _EditGoalsPencilButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditGoalsPencilButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Hedefleri Düzenle',
      child: Material(
        color: FitRexColors.cardAlt,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: FitRexColors.border),
            ),
            child: const Icon(
              Icons.edit_rounded,
              size: 15,
              color: FitRexColors.gold,
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalPresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GoalPresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: FitRexColors.cardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: FitRexColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: FitRexColors.gold,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _CalorieHistoryPillButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _CalorieHistoryPillButton({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FitRexColors.cardAlt,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FitRexColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.history_rounded,
                  size: 15, color: FitRexColors.gold),
              const SizedBox(width: 5),
              Text(
                'Geçmiş ($count)',
                style: const TextStyle(
                  color: FitRexColors.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showCalorieHistorySheet(BuildContext context, FitRexStore store) {
  CalorieHistoryDay? selectedDay;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: FitRexColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final history = store.calorieHistory;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.78,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: selectedDay == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Geçmiş Kalori Günlüğü',
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${history.length} gün',
                              style: const TextStyle(
                                  color: FitRexColors.muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'O gün yediklerinizi görmek için bir güne dokunun.',
                          style: TextStyle(
                              color: FitRexColors.muted, fontSize: 12.5),
                        ),
                        const SizedBox(height: 12),
                        if (history.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: FitRexColors.cardAlt,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: FitRexColors.border),
                            ),
                            child: const Text(
                              'Henüz geçmiş gün kaydı bulunmuyor. Gün bittiğinde öğünleriniz otomatik olarak buraya kaydedilir.',
                              style: TextStyle(
                                  color: FitRexColors.muted, fontSize: 13),
                            ),
                          )
                        else
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: history.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final day = history[i];
                                final dt = DateUtilsTr.tryParseKey(day.dateKey);
                                final dateLabel = dt != null
                                    ? DateUtilsTr.formatDayMonthWeekday(dt)
                                    : day.dateKey;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () =>
                                      setSheetState(() => selectedDay = day),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: FitRexColors.cardAlt,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                          color: FitRexColors.border),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                dateLabel,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${day.meals.length} öğün · ${day.totalProtein}g P · ${day.totalCarbs}g K · ${day.totalFat}g Y',
                                                style: const TextStyle(
                                                  color: FitRexColors.muted,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${day.totalKcal} kcal',
                                              style: const TextStyle(
                                                color: FitRexColors.gold,
                                                fontFamily: 'monospace',
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            Text(
                                              'Hedef ${day.kcalGoal}',
                                              style: const TextStyle(
                                                color: FitRexColors.muted,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: FitRexColors.muted,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    )
                  : _CalorieDayDetailView(
                      day: selectedDay!,
                      onBack: () => setSheetState(() => selectedDay = null),
                    ),
            ),
          ),
        );
      },
    ),
  );
}

class _CalorieDayDetailView extends StatelessWidget {
  final CalorieHistoryDay day;
  final VoidCallback onBack;

  const _CalorieDayDetailView({
    required this.day,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final dt = DateUtilsTr.tryParseKey(day.dateKey);
    final dateLabel =
        dt != null ? DateUtilsTr.formatDayMonthWeekday(dt) : day.dateKey;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onBack,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: FitRexColors.cardAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: FitRexColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded,
                        size: 16, color: FitRexColors.gold),
                    SizedBox(width: 4),
                    Text('Günler',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                dateLabel,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '${day.totalKcal} / ${day.kcalGoal} kcal',
              style: const TextStyle(
                color: FitRexColors.gold,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: FitRexColors.cardAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FitRexColors.border),
          ),
          child: Text(
            'Protein: ${day.totalProtein}g  ·  Karb: ${day.totalCarbs}g  ·  Yağ: ${day.totalFat}g',
            style: const TextStyle(
              color: FitRexColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: day.meals.length,
            separatorBuilder: (_, _) => const Divider(
              height: 1,
              color: FitRexColors.border,
            ),
            itemBuilder: (_, i) {
              final m = day.meals[i];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${m.protein}g P · ${m.carbs}g K · ${m.fat}g Y',
                            style: const TextStyle(
                                color: FitRexColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${m.kcal} kcal',
                      style: const TextStyle(
                        color: FitRexColors.gold,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
