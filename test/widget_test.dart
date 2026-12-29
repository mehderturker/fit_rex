import 'package:flutter_test/flutter_test.dart';
import 'package:fit_rex/main.dart';
import 'package:fit_rex/state/fit_rex_store.dart';
import 'package:fit_rex/utils/date_utils_tr.dart';
import 'package:fit_rex/utils/workout_validators.dart';

void main() {
  testWidgets('FitRexApp renders 4 navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const FitRexApp());
    await tester.pumpAndSettle();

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
}
