import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/body_regions_data.dart';
import '../models/fit_rex_models.dart';
import '../state/fit_rex_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils_tr.dart';

class CaloriesScreen extends StatelessWidget {
  final FitRexStore store;

  const CaloriesScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final kcal = store.totalKcal;
    final ratio = (kcal / store.kcalGoal).clamp(0.0, 1.0);
    final rem = (store.kcalGoal - kcal).clamp(0, 99999);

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
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            child: Column(
              children: [
                SizedBox(
                  width: 164,
                  height: 164,
                  child: CustomPaint(
                    painter: _CalorieRingPainter(ratio: ratio),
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
                  rem > 0
                      ? '$rem kcal daha alabilirsiniz'
                      : 'Günlük kalori hedefi tamamlandı! ✓',
                  style: const TextStyle(
                      color: FitRexColors.gold,
                      fontSize: 13,
                      fontWeight: FontWeight.w700),
                ),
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

        // Öğün Listesi
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Bugünkü Öğünler',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text('${store.meals.length} kayıt',
                        style: const TextStyle(color: FitRexColors.muted, fontSize: 12.5)),
                  ],
                ),
                const SizedBox(height: 6),
                ...store.meals.map((m) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: FitRexColors.border, width: 0.7)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name,
                                    style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w700)),
                                Text('${m.protein}g P · ${m.carbs}g K · ${m.fat}g Y',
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
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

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
      ],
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

class _CalorieRingPainter extends CustomPainter {
  final double ratio;
  const _CalorieRingPainter({required this.ratio});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final bgPaint = Paint()
      ..color = FitRexColors.cardAlt
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    final fgPaint = Paint()
      ..color = FitRexColors.gold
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
      oldDelegate.ratio != ratio;
}
