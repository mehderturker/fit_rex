import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fit_rex/main.dart';
import 'package:fit_rex/models/fit_rex_models.dart';
import 'package:fit_rex/screens/calories_screen.dart';
import 'package:fit_rex/screens/regions_screen.dart';
import 'package:fit_rex/state/fit_rex_store.dart';
import 'package:fit_rex/theme/app_theme.dart';
import 'package:fit_rex/utils/date_utils_tr.dart';
import 'package:fit_rex/utils/workout_validators.dart';
import 'package:fit_rex/widgets/exercise_animation_view.dart';

void main() {
  testWidgets('FitRexApp renders 4 navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    expect(find.text('ANA SAYFA'), findsOneWidget);
    expect(find.text('Merhaba, Türker'), findsOneWidget);
    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Antrenman'), findsOneWidget);
    expect(find.text('Geçmiş'), findsOneWidget);
    expect(find.text('Kalori'), findsOneWidget);
    expect(find.text('Bölgeler'), findsNothing);
  });

  test('WorkoutValidator Strength Level advanced averages work', () {
    // Bench Press: soft warn 125, next warn 160, extreme red warn 210
    expect(
      WorkoutValidator.checkKg('Barbell Bench Press', 'Göğüs', 100).status,
      WeightCheckStatus.ok,
    );
    final warn130 = WorkoutValidator.checkKg('Barbell Bench Press', 'Göğüs', 130);
    expect(warn130.status, WeightCheckStatus.softWarn);
    expect(warn130.thresholdTriggered, 125);

    // After acknowledging 125, 145 kg should NOT warn again
    expect(
      WorkoutValidator.checkKg(
        'Barbell Bench Press',
        'Göğüs',
        145,
        acknowledgedThreshold: 125,
      ).status,
      WeightCheckStatus.ok,
    );

    // Next soft warning triggers above 160 kg
    final warn170 = WorkoutValidator.checkKg(
      'Barbell Bench Press',
      'Göğüs',
      170,
      acknowledgedThreshold: 125,
    );
    expect(warn170.status, WeightCheckStatus.softWarn);
    expect(warn170.thresholdTriggered, 160);

    // Extreme weight like 1510 kg triggers extreme red warning
    expect(
      WorkoutValidator.checkKg('Barbell Bench Press', 'Göğüs', 1510).status,
      WeightCheckStatus.extremeWarn,
    );
  });

  test('Multiple workouts on same day and only completed sets counted', () {
    final store = FitRexStore();
    store.startNewWorkout('Sabah Push');
    store.addExercise(
      name: 'Barbell Bench Press',
      region: 'Göğüs',
      meta: '',
      setCount: 2,
      reps: 8,
      kg: 80,
    );
    // Complete only set 0 (640 kg), leave set 1 unchecked
    store.toggleSetDone(0, 0);
    final vol1 = store.finishWorkout();
    expect(vol1, 640);

    store.startNewWorkout('Akşam Pull');
    store.addExercise(
      name: 'Lat Pulldown',
      region: 'Sırt',
      meta: '',
      setCount: 1,
      reps: 10,
      kg: 60,
    );
    store.toggleSetDone(0, 0);
    final vol2 = store.finishWorkout();
    expect(vol2, 600);

    final todayWorkouts = store.workoutsForDate(DateUtilsTr.dateOnly(DateTime.now()));
    expect(todayWorkouts.length, 2);
    expect(todayWorkouts[0].title, contains('Akşam Pull'));
    expect(todayWorkouts[1].title, contains('Sabah Push'));
    expect(todayWorkouts[1].volume, '640 kg');
  });

  test('Calorie history archives days and computes totals', () {
    final store = FitRexStore();
    expect(store.calorieHistory.length, 3);

    store.archiveMealsForDate(
      '2026-12-24',
      const [
        MealEntry(name: 'Kahvaltı · Yumurta', kcal: 400, protein: 25, carbs: 20, fat: 24),
        MealEntry(name: 'Akşam · Tavuk', kcal: 650, protein: 50, carbs: 60, fat: 20),
      ],
      goal: 2400,
    );

    final dec24 = store.calorieHistory.firstWhere((d) => d.dateKey == '2026-12-24');
    expect(dec24.totalKcal, 1050);
    expect(dec24.totalProtein, 75);
    expect(dec24.totalCarbs, 80);
    expect(dec24.totalFat, 44);
    expect(dec24.meals.length, 2);
  });

  testWidgets('Calorie history sheet opens and drills into day meals',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    // HomeScreen shows compact Geçmiş (3) pill on calorie card
    expect(find.text('Geçmiş (3)'), findsOneWidget);
    await tester.tap(find.text('Geçmiş (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Geçmiş Kalori Günlüğü'), findsOneWidget);

    // Tap the first seeded day to view its meals
    await tester.tap(find.textContaining('öğün').first);
    await tester.pumpAndSettle();

    expect(find.text('Günler'), findsOneWidget);
    expect(find.textContaining('Kahvaltı'), findsOneWidget);
  });

  test('Custom nutrition goals update base and active targets', () {
    final store = FitRexStore();
    store.updateNutritionGoals(kcal: 1950, protein: 150, carbs: 190, fat: 65);
    expect(store.baseKcalGoal, 1950);
    expect(store.kcalGoal, 1950);
    expect(store.pGoal, 150);
    expect(store.cGoal, 190);
    expect(store.fGoal, 65);

    // Finishing a workout does NOT add any effort bonus
    store.startNewWorkout('Test');
    store.finishWorkout();
    expect(store.kcalGoal, 1950);
    expect(store.pGoal, 150);
    expect(store.baseKcalGoal, 1950);
  });

  test('calorieProgressColor transitions green -> gold (last 400) -> red (over)', () {
    expect(calorieProgressColor(1800, 2400), FitRexColors.green);
    expect(calorieProgressColor(1999, 2400), FitRexColors.green);
    expect(calorieProgressColor(2000, 2400), FitRexColors.gold);
    expect(calorieProgressColor(2400, 2400), FitRexColors.gold);
    expect(calorieProgressColor(2401, 2400), FitRexColors.red);
  });

  testWidgets('CaloriesScreen Hedefler sheet updates daily goal',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kalori'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Günlük Kalori & Makro Hedefleri'), findsOneWidget);
    await tester.tap(find.text('Definasyon (1900)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hedefleri Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Hedef: 1900 kcal'), findsOneWidget);
  });

  testWidgets('Saved workout menu removes Rename and edit sheet edits sets',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Antrenman'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('Yeniden Adlandır'), findsNothing);
    expect(find.text('Düzenle & Hareket Ekle'), findsOneWidget);

    await tester.tap(find.text('Düzenle & Hareket Ekle'));
    await tester.pumpAndSettle();

    expect(find.text('3 set'), findsOneWidget);
    expect(find.text('1. Set'), findsWidgets);
    expect(find.text('Set Ekle'), findsWidgets);
  });

  testWidgets('RegionsPickerPage supports different weights and reps per set',
      (WidgetTester tester) async {
    final store = FitRexStore();
    WorkoutExercise? picked;

    await tester.pumpWidget(
      MaterialApp(
        home: RegionsPickerPage(
          store: store,
          onExercisePicked: (ex) => picked = ex,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Göğüs'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Seç').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(ExerciseAnimationView), findsOneWidget);

    // Top 3 fields: Set Sayısı *, Tekrar *, Ağırlık (kg)
    await tester.enterText(find.byType(TextField).at(0), '3');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.enterText(find.byType(TextField).at(2), '100');
    await tester.pump();

    expect(find.text('1. Set'), findsOneWidget);
    expect(find.text('2. Set'), findsOneWidget);
    expect(find.text('3. Set'), findsOneWidget);

    // Customize 2nd set (indices: 3,4 -> 1st set; 5,6 -> 2nd set; 7,8 -> 3rd set)
    await tester.enterText(find.byType(TextField).at(5), '110');
    await tester.enterText(find.byType(TextField).at(6), '5');
    await tester.enterText(find.byType(TextField).at(7), '120');
    await tester.enterText(find.byType(TextField).at(8), '4');
    await tester.pump();

    await tester.ensureVisible(find.text('Antrenmana Ekle +'));
    await tester.pump();
    await tester.tap(find.text('Antrenmana Ekle +'));
    await tester.pumpAndSettle();

    expect(picked, isNotNull);
    expect(picked!.sets.length, 3);
    expect(picked!.sets[0].kg, 100);
    expect(picked!.sets[0].reps, 8);
    expect(picked!.sets[1].kg, 110);
    expect(picked!.sets[1].reps, 5);
    expect(picked!.sets[2].kg, 120);
    expect(picked!.sets[2].reps, 4);
  });

  test('Midnight 00:00 day rollover archives meals and resets daily calories', () {
    final store = FitRexStore();
    store.updateNutritionGoals(kcal: 2100, protein: 145, carbs: 220, fat: 70);
    final prevKey = store.mealsDateKey;
    final prevMealCount = store.meals.length;
    expect(prevMealCount, greaterThan(0));

    // Simulate clock crossing 00:00 into the next day
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final midnight = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 0, 0, 1);
    final changed = store.syncDayIfChanged(nowOverride: midnight);

    expect(changed, isTrue);
    expect(store.meals, isEmpty);
    expect(store.totalKcal, 0);
    expect(store.kcalGoal, 2100);
    expect(store.pGoal, 145);
    expect(store.mealsDateKey, DateUtilsTr.toKey(DateUtilsTr.dateOnly(midnight)));

    final archived = store.calorieHistory.firstWhere((d) => d.dateKey == prevKey);
    expect(archived.meals.length, prevMealCount);
  });

  testWidgets('CaloriesScreen expands meal macros on tap and adds routine meal',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kalori'));
    await tester.pumpAndSettle();

    // Macro details hidden until tapped
    expect(find.textContaining('P: 28g'), findsNothing);
    await tester.tap(find.text('Kahvaltı · Yulaf, yoğurt ve muz'));
    await tester.pumpAndSettle();
    expect(find.textContaining('P: 28g'), findsOneWidget);

    // Routine meal quick-add increases total kcal (1840 + 450 = 2290)
    await tester.scrollUntilVisible(find.text('6 Haşlanmış Yumurta'), 200);
    await tester.tap(find.text('6 Haşlanmış Yumurta'));
    await tester.pumpAndSettle();
    expect(find.text('2290'), findsOneWidget);
  });

  test('classifyExerciseMotion maps exercises to expected motion patterns', () {
    expect(
      classifyExerciseMotion('Barbell Bench Press', 'Göğüs').motion,
      ExerciseMotionType.benchPress,
    );
    expect(
      classifyExerciseMotion('Barbell Back Squat', 'Bacak').motion,
      ExerciseMotionType.squat,
    );
    expect(
      classifyExerciseMotion('Lat Pulldown', 'Sırt').motion,
      ExerciseMotionType.latPulldown,
    );
    expect(
      classifyExerciseMotion('EZ-Bar Biceps Curl', 'Biceps').motion,
      ExerciseMotionType.bicepsCurl,
    );
    expect(
      classifyExerciseMotion('Plank', 'Karın').motion,
      ExerciseMotionType.plank,
    );

    final bench = classifyExerciseMotion('Barbell Bench Press', 'Göğüs');
    expect(bench.activation.primary, ['Göğüs']);
    expect(bench.activation.secondary, containsAll(['Ön Omuz', 'Arka Kol']));
    expect(bench.activation.stabilizer, ['Karın']);
  });

  testWidgets('RegionsPickerPage Gelişmiş mode groups sub-regions by parent muscle group',
      (WidgetTester tester) async {
    final store = FitRexStore();
    await tester.pumpWidget(
      MaterialApp(
        home: RegionsPickerPage(
          store: store,
          isBrowseOnly: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gelişmiş'));
    await tester.pumpAndSettle();

    expect(find.text('Tümü'), findsOneWidget);
    expect(find.text('Göğüs'), findsOneWidget);
    expect(find.text('Arka Kol (Triceps)'), findsOneWidget);
    expect(find.text('GÖĞÜS · 3 ALT BÖLGE'), findsOneWidget);

    await tester.tap(find.text('Göğüs'));
    await tester.pumpAndSettle();

    expect(find.text('Üst Göğüs (Clavicular)'), findsOneWidget);
    expect(find.text('Orta / Normal Göğüs (Sternal)'), findsOneWidget);
    expect(find.text('Alt Göğüs (Lower Chest)'), findsOneWidget);
    expect(find.text('Latissimus Dorsi (Kanat)'), findsNothing);

    await tester.tap(find.text('Üst Göğüs (Clavicular)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ANATOMİK ODAK:'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sırt'));
    await tester.pumpAndSettle();
    expect(find.text('SIRT · 4 ALT BÖLGE'), findsOneWidget);
    expect(find.text('Üst Trapez (Upper Trapezius)'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Orta Sırt & Rhomboid (Mid-Back)'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 200));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Karın'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karın'));
    await tester.pumpAndSettle();
    expect(find.text('KARIN · 4 ALT BÖLGE'), findsOneWidget);
    expect(find.text('Üst Karın (Upper Abs)'), findsOneWidget);
    expect(find.text('Alt Karın (Lower Abs)'), findsOneWidget);
  });

  test('Exact equipment animations resolve and mismatched exercises return null', () {
    expect(kCustomMotionMediaSlugs.length, ExerciseMotionType.values.length);
    expect(
      resolveCustomMediaSlug('Barbell Bench Press', ExerciseMotionType.benchPress),
      'barbell_bench_press',
    );
    expect(
      resolveCustomMediaSlug('Seated Leg Curl', ExerciseMotionType.legCurl),
      'leg_curl',
    );
    expect(
      resolveCustomMediaSlug('Flat Dumbbell Press', ExerciseMotionType.benchPress),
      'dumbbell_bench_press',
    );
    expect(
      resolveCustomMediaSlug('Seated Dumbbell Shoulder Press', ExerciseMotionType.overheadPress),
      'dumbbell_shoulder_press',
    );
    expect(
      resolveCustomMediaSlug('Barbell Biceps Curl', ExerciseMotionType.bicepsCurl),
      'barbell_biceps_curl',
    );
    expect(
      resolveCustomMediaSlug('Cable Biceps Curl', ExerciseMotionType.bicepsCurl),
      'cable_biceps_curl',
    );
    expect(
      resolveCustomMediaSlug('Cable Crossover', ExerciseMotionType.chestFly),
      'cable_crossover',
    );
    expect(
      resolveCustomMediaSlug('Dumbbell Goblet Squat', ExerciseMotionType.squat),
      'goblet_squat',
    );
    expect(
      resolveCustomMediaSlug('Chest Press Machine', ExerciseMotionType.benchPress),
      'machine_chest_press',
    );
    expect(
      resolveCustomMediaSlug('Romanian Deadlift (RDL)', ExerciseMotionType.deadlift),
      'romanian_deadlift',
    );
    expect(
      resolveCustomMediaSlug('Hammer Curl', ExerciseMotionType.bicepsCurl),
      'hammer_curl',
    );
    expect(
      resolveCustomMediaSlug('Face Pull', ExerciseMotionType.bentOverRow),
      'face_pull',
    );
    expect(
      resolveCustomMediaSlug('Bulgarian Split Squat', ExerciseMotionType.squat),
      'bulgarian_split_squat',
    );
    expect(
      resolveCustomMediaSlug('Reverse Pec Deck Fly', ExerciseMotionType.bentOverRow),
      'reverse_pec_deck_fly',
    );
    expect(
      resolveCustomMediaSlug('Smith Machine Squat', ExerciseMotionType.squat),
      'smith_squat',
    );
    expect(
      resolveCustomMediaSlug('Ab Wheel Rollout', ExerciseMotionType.plank),
      'ab_wheel_rollout',
    );
    expect(
      resolveCustomMediaSlug('Sissy Squat', ExerciseMotionType.squat),
      'sissy_squat',
    );
    expect(
      resolveCustomMediaSlug('Tate Press', ExerciseMotionType.skullCrusher),
      'tate_press',
    );
    expect(
      resolveCustomMediaSlug('Heel Touches', ExerciseMotionType.crunch),
      'heel_touches',
    );
    expect(
      resolveCustomMediaSlug('Flutter Kicks', ExerciseMotionType.legRaise),
      'flutter_kicks',
    );
    expect(
      resolveCustomMediaSlug('Side Plank Hip Dip', ExerciseMotionType.plank),
      'side_plank_hip_dip',
    );
    expect(
      resolveCustomMediaSlug('Standing Single-Leg Curl', ExerciseMotionType.legCurl),
      'standing_single_leg_curl',
    );
    expect(
      resolveCustomMediaSlug('Resistance Band Squat', ExerciseMotionType.squat),
      'resistance_band_squat',
    );
    expect(hasExactExerciseAnimation('Nonexistent Exercise XYZ'), isFalse);
  });

  testWidgets('CaloriesScreen meal tap shows Düzenle and Sil and updates meal',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kalori'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kahvaltı · Yulaf, yoğurt ve muz'));
    await tester.pumpAndSettle();

    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Sil'), findsOneWidget);

    await tester.tap(find.text('Düzenle'));
    await tester.pumpAndSettle();
    expect(find.text('Öğünü Düzenle'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '500');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('500 kcal'), findsOneWidget);
  });

  testWidgets('Saved workout tap opens read-only view with pinned Düzenle button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Antrenman'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('hareket').first);
    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı Antrenman Programı'), findsOneWidget);
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Set Ekle'), findsNothing);

    await tester.tap(find.text('Düzenle'));
    await tester.pumpAndSettle();
    expect(find.text('PROGRAMI DÜZENLE'), findsOneWidget);
  });

  test('Routine meal edit, set types, exercise notes, and PR records work', () {
    final store = FitRexStore();

    // #5 Routine meal update
    final initialCount = store.routineMeals.length;
    expect(initialCount, greaterThan(0));
    store.updateRoutineMealAt(
      0,
      const MealEntry(
        name: '8 Haşlanmış Yumurta',
        kcal: 600,
        protein: 48,
        carbs: 4,
        fat: 40,
      ),
    );
    expect(store.routineMeals.length, initialCount);
    expect(store.routineMeals.first.name, '8 Haşlanmış Yumurta');

    // #4 Set type cycling & exercise note
    store.startNewWorkout('Test');
    store.addExercise(
      name: 'Barbell Bench Press',
      region: 'Göğüs',
      meta: 'Göğüs · Barbell',
      setCount: 1,
      reps: 8,
      kg: 80,
    );
    expect(store.exercises.first.sets.first.setType, 'normal');
    store.cycleSetType(0, 0);
    expect(store.exercises.first.sets.first.setType, 'warmup');
    store.cycleSetType(0, 0);
    expect(store.exercises.first.sets.first.setType, 'drop');
    store.cycleSetType(0, 0);
    expect(store.exercises.first.sets.first.setType, 'failure');
    store.cycleSetType(0, 0);
    expect(store.exercises.first.sets.first.setType, 'normal');

    store.updateExerciseNote(0, 'Sehpa 3. delik');
    expect(store.exercises.first.note, 'Sehpa 3. delik');

    // #2 PR record computation
    store.toggleSetDone(0, 0);
    expect(store.isNewPrSet('Barbell Bench Press', store.exercises.first.sets.first), isTrue);
    store.finishWorkout();
    final rec = store.recordForExercise('Barbell Bench Press');
    expect(rec, isNotNull);
    expect(rec!.maxKg, 80);
    expect(rec.repsAtMaxKg, 8);
    expect(rec.bestEstimated1RM, greaterThan(80));
  });
}
