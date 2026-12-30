import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/body_regions_data.dart';
import '../models/fit_rex_models.dart';
import '../utils/date_utils_tr.dart';

class WeekDayStatus {
  final String label;
  final int dayNum;
  bool done;
  final bool isToday;

  WeekDayStatus({
    required this.label,
    required this.dayNum,
    this.done = false,
    this.isToday = false,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'dayNum': dayNum,
        'done': done,
        'isToday': isToday,
      };

  factory WeekDayStatus.fromJson(Map<String, dynamic> json) => WeekDayStatus(
        label: json['label'] as String? ?? '',
        dayNum: (json['dayNum'] as num?)?.toInt() ?? 1,
        done: json['done'] as bool? ?? false,
        isToday: json['isToday'] as bool? ?? false,
      );
}

class FitRexStore extends ChangeNotifier {
  static const _storageKey = 'fit_rex_local_state_v3';

  int baseKcalGoal = 2400;
  int basePGoal = 160;
  int baseCGoal = 260;
  int baseFGoal = 80;
  int kcalGoal = 2400;
  int pGoal = 160;
  int cGoal = 260;
  int fGoal = 80;
  bool workoutFinishedToday = false;
  String mealsDateKey = '';
  DateTime selectedHistoryDate = DateUtilsTr.dateOnly(DateTime.now());
  DateTime focusedHistoryMonth =
      DateTime(DateTime.now().year, DateTime.now().month, 1);

  bool hasActiveWorkout = false;
  bool workoutMinimized = false;
  String activeWorkoutName = 'Yeni Antrenman';
  int workoutElapsedSeconds = 0;
  Timer? _workoutTimer;
  List<WorkoutExercise> exercises = [];

  List<SavedWorkout> savedWorkouts = [];
  List<RegionExercise> customRegionExercises = [];
  Map<String, double> acknowledgedWeightThresholds = {};
  List<MealEntry> meals = [];
  List<MealEntry> routineMeals = [];
  List<CalorieHistoryDay> calorieHistory = [];
  List<WorkoutHistoryDay> historyList = [];

  int restSecondsLeft = 0;
  Timer? _restTimer;
  Timer? _midnightTimer;

  FitRexStore() {
    _seedDefaults();
  }

  void _seedDefaults() {
    final now = DateTime.now();
    final today = DateUtilsTr.dateOnly(now);
    final todayKey = DateUtilsTr.toKey(today);

    baseKcalGoal = 2400;
    basePGoal = 160;
    baseCGoal = 260;
    baseFGoal = 80;
    kcalGoal = 2400;
    pGoal = 160;
    cGoal = 260;
    fGoal = 80;
    workoutFinishedToday = false;
    mealsDateKey = todayKey;
    selectedHistoryDate = today;
    focusedHistoryMonth = DateTime(today.year, today.month, 1);
    hasActiveWorkout = false;
    workoutMinimized = false;
    activeWorkoutName = 'Yeni Antrenman';
    workoutElapsedSeconds = 0;
    _workoutTimer?.cancel();
    exercises = [];
    customRegionExercises = [];
    acknowledgedWeightThresholds = {};

    savedWorkouts = [
      SavedWorkout(
        id: 'push_day',
        name: 'Push Day (Chest · Shoulder · Triceps)',
        exercises: [
          WorkoutExercise(
            name: 'Barbell Bench Press',
            region: 'Göğüs',
            meta: 'Göğüs · Barbell · Flat Bench',
            sets: [
              WorkoutSet(prev: '75 kg × 8', kg: 77.5, reps: 8),
              WorkoutSet(prev: '75 kg × 8', kg: 77.5, reps: 8),
              WorkoutSet(prev: '75 kg × 8', kg: 77.5, reps: 8),
            ],
          ),
          WorkoutExercise(
            name: 'Seated Dumbbell Shoulder Press',
            region: 'Omuz',
            meta: 'Omuz · Dumbbells · Bench',
            sets: [
              WorkoutSet(prev: '20 kg × 10', kg: 20, reps: 10),
              WorkoutSet(prev: '20 kg × 10', kg: 22.5, reps: 8),
            ],
          ),
          WorkoutExercise(
            name: 'Cable Rope Triceps Pushdown',
            region: 'Arka Kol (Triceps)',
            meta: 'Arka Kol · Cable · Rope',
            sets: [
              WorkoutSet(prev: '25 kg × 12', kg: 25, reps: 12),
              WorkoutSet(prev: '25 kg × 12', kg: 25, reps: 12),
            ],
          ),
        ],
      ),
      SavedWorkout(
        id: 'pull_day',
        name: 'Pull Day (Back · Biceps)',
        exercises: [
          WorkoutExercise(
            name: 'Lat Pulldown',
            region: 'Sırt',
            meta: 'Sırt · Cable Machine',
            sets: [
              WorkoutSet(prev: '55 kg × 10', kg: 55, reps: 10),
              WorkoutSet(prev: '55 kg × 10', kg: 60, reps: 10),
            ],
          ),
          WorkoutExercise(
            name: 'Seated Cable Row',
            region: 'Sırt',
            meta: 'Sırt · Cable Machine',
            sets: [
              WorkoutSet(prev: '60 kg × 10', kg: 62.5, reps: 10),
              WorkoutSet(prev: '60 kg × 10', kg: 62.5, reps: 10),
            ],
          ),
          WorkoutExercise(
            name: 'EZ-Bar Curl',
            region: 'Ön Kol (Biceps)',
            meta: 'Ön Kol · EZ-Bar',
            sets: [
              WorkoutSet(prev: '27.5 kg × 10', kg: 27.5, reps: 10),
              WorkoutSet(prev: '27.5 kg × 10', kg: 27.5, reps: 10),
            ],
          ),
        ],
      ),
    ];

    meals = const [
      MealEntry(name: 'Kahvaltı · Yulaf, yoğurt ve muz', kcal: 540, protein: 28, carbs: 76, fat: 12),
      MealEntry(name: 'Öğle · Tavuk, bulgur ve salata', kcal: 720, protein: 56, carbs: 82, fat: 16),
      MealEntry(name: 'Akşam · Somon ve fırın sebze', kcal: 580, protein: 48, carbs: 53, fat: 24),
    ].toList();

    routineMeals = const [
      MealEntry(name: '6 Haşlanmış Yumurta', kcal: 450, protein: 36, carbs: 3, fat: 32),
      MealEntry(name: '200g Tavuk Göğsü + Pilav', kcal: 620, protein: 52, carbs: 68, fat: 12),
      MealEntry(name: 'Yulaf + Muz + Yoğurt', kcal: 480, protein: 22, carbs: 70, fat: 11),
      MealEntry(name: '1 Ölçek Whey Protein', kcal: 120, protein: 24, carbs: 3, fat: 1),
    ].toList();

    final d1 = today.subtract(const Duration(days: 1));
    final d2 = today.subtract(const Duration(days: 2));
    final d3 = today.subtract(const Duration(days: 3));
    final d5 = today.subtract(const Duration(days: 5));
    final d6 = today.subtract(const Duration(days: 6));

    calorieHistory = [
      CalorieHistoryDay(
        dateKey: DateUtilsTr.toKey(d1),
        kcalGoal: 2400,
        meals: const [
          MealEntry(name: 'Kahvaltı · Yumurta, peynir ve tam buğday ekmek', kcal: 520, protein: 32, carbs: 42, fat: 22),
          MealEntry(name: 'Öğle · Izgara tavuk göğsü ve pirinç pilavı', kcal: 780, protein: 58, carbs: 94, fat: 14),
          MealEntry(name: 'Ara Öğün · Protein shake ve badem', kcal: 310, protein: 30, carbs: 12, fat: 16),
          MealEntry(name: 'Akşam · Köfte, yoğurt ve mevsim salata', kcal: 640, protein: 46, carbs: 38, fat: 28),
        ],
      ),
      CalorieHistoryDay(
        dateKey: DateUtilsTr.toKey(d2),
        kcalGoal: 2750,
        meals: const [
          MealEntry(name: 'Kahvaltı · Yulaf ezmesi ve fıstık ezmesi', kcal: 590, protein: 26, carbs: 74, fat: 20),
          MealEntry(name: 'Öğle · Et sote, bulgur pilavı ve ayran', kcal: 840, protein: 54, carbs: 88, fat: 26),
          MealEntry(name: 'Akşam · Ton balıklı makarna ve salata', kcal: 690, protein: 48, carbs: 84, fat: 16),
        ],
      ),
      CalorieHistoryDay(
        dateKey: DateUtilsTr.toKey(d5),
        kcalGoal: 2400,
        meals: const [
          MealEntry(name: 'Kahvaltı · Menemen ve 2 dilim ekşi maya', kcal: 480, protein: 24, carbs: 44, fat: 22),
          MealEntry(name: 'Öğle · Tavuk şiş, lavaş ve köz biber', kcal: 710, protein: 52, carbs: 70, fat: 20),
          MealEntry(name: 'Akşam · Mercimek çorbası ve ızgara levrek', kcal: 610, protein: 46, carbs: 48, fat: 22),
        ],
      ),
    ];

    historyList = [
      WorkoutHistoryDay(
        id: 'seed_1',
        dateKey: DateUtilsTr.toKey(d1),
        day: d1.day,
        title: '${DateUtilsTr.formatDayMonthWeekday(d1)} · Leg Day',
        duration: '48 dk',
        volume: '5.150 kg',
        items: const [
          HistoryItem(name: 'Barbell Back Squat', detail: '4 set · 90 kg × 8', note: 'Derinlik iyi, bel sabit.'),
          HistoryItem(name: 'Romanian Deadlift (RDL)', detail: '3 set · 80 kg × 10', note: 'Arka bacak gerginliği tam.'),
        ],
        exercises: [
          WorkoutExercise(
            name: 'Barbell Back Squat',
            region: 'Bacak',
            meta: 'Bacak · Barbell · Rack',
            sets: [WorkoutSet(prev: '90 kg × 8', kg: 90, reps: 8)],
          ),
          WorkoutExercise(
            name: 'Romanian Deadlift (RDL)',
            region: 'Bacak',
            meta: 'Bacak · Barbell / Dumbbells',
            sets: [WorkoutSet(prev: '80 kg × 10', kg: 80, reps: 10)],
          ),
        ],
      ),
      WorkoutHistoryDay(
        id: 'seed_2',
        dateKey: DateUtilsTr.toKey(d2),
        day: d2.day,
        title: '${DateUtilsTr.formatDayMonthWeekday(d2)} · Push Day',
        duration: '42 dk',
        volume: '4.200 kg',
        items: const [
          HistoryItem(name: 'Barbell Bench Press', detail: '3 set · 75 kg × 8', note: 'Son sette formu korudum.'),
          HistoryItem(name: 'Dumbbell Lateral Raise', detail: '4 set · 10 kg × 12', note: 'Yan omuz yanması çok iyi.'),
        ],
        exercises: [
          WorkoutExercise(
            name: 'Barbell Bench Press',
            region: 'Göğüs',
            meta: 'Göğüs · Barbell · Flat Bench',
            sets: [WorkoutSet(prev: '75 kg × 8', kg: 75, reps: 8)],
          ),
          WorkoutExercise(
            name: 'Dumbbell Lateral Raise',
            region: 'Omuz',
            meta: 'Omuz · Dumbbells',
            sets: [WorkoutSet(prev: '10 kg × 12', kg: 10, reps: 12)],
          ),
        ],
      ),
      WorkoutHistoryDay(
        id: 'seed_3',
        dateKey: DateUtilsTr.toKey(d3),
        day: d3.day,
        title: '${DateUtilsTr.formatDayMonthWeekday(d3)} · Upper Body',
        duration: '46 dk',
        volume: '3.950 kg',
        items: const [
          HistoryItem(name: 'Incline Dumbbell Press', detail: '3 set · 25 kg × 10', note: 'Üst göğüs odaklı.'),
          HistoryItem(name: 'Seated Cable Row', detail: '3 set · 60 kg × 10', note: 'Kontrollü iniş.'),
        ],
        exercises: [
          WorkoutExercise(
            name: 'Incline Dumbbell Press',
            region: 'Göğüs',
            meta: 'Göğüs · Dumbbells · Incline Bench',
            sets: [WorkoutSet(prev: '25 kg × 10', kg: 25, reps: 10)],
          ),
          WorkoutExercise(
            name: 'Seated Cable Row',
            region: 'Sırt',
            meta: 'Sırt · Cable Machine',
            sets: [WorkoutSet(prev: '60 kg × 10', kg: 60, reps: 10)],
          ),
        ],
      ),
      WorkoutHistoryDay(
        id: 'seed_6',
        dateKey: DateUtilsTr.toKey(d6),
        day: d6.day,
        title: '${DateUtilsTr.formatDayMonthWeekday(d6)} · Full Body',
        duration: '50 dk',
        volume: '4.600 kg',
        items: const [
          HistoryItem(name: 'Leg Press', detail: '3 set · 140 kg × 10', note: 'Dizler rahat.'),
          HistoryItem(name: 'Lat Pulldown', detail: '3 set · 55 kg × 10', note: 'Tam çekiş.'),
        ],
        exercises: [
          WorkoutExercise(
            name: 'Leg Press',
            region: 'Bacak',
            meta: 'Bacak · Machine',
            sets: [WorkoutSet(prev: '140 kg × 10', kg: 140, reps: 10)],
          ),
          WorkoutExercise(
            name: 'Lat Pulldown',
            region: 'Sırt',
            meta: 'Sırt · Cable Machine',
            sets: [WorkoutSet(prev: '55 kg × 10', kg: 55, reps: 10)],
          ),
        ],
      ),
    ];
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final today = DateUtilsTr.dateOnly(DateTime.now());
      final todayKey = DateUtilsTr.toKey(today);

      kcalGoal = (data['kcalGoal'] as num?)?.toInt() ?? 2400;
      pGoal = (data['pGoal'] as num?)?.toInt() ?? 160;
      cGoal = (data['cGoal'] as num?)?.toInt() ?? 260;
      fGoal = (data['fGoal'] as num?)?.toInt() ?? 80;
      workoutFinishedToday = data['workoutFinishedToday'] as bool? ?? false;
      baseKcalGoal = (data['baseKcalGoal'] as num?)?.toInt() ?? kcalGoal;
      basePGoal = (data['basePGoal'] as num?)?.toInt() ?? pGoal;
      baseCGoal = (data['baseCGoal'] as num?)?.toInt() ?? cGoal;
      baseFGoal = (data['baseFGoal'] as num?)?.toInt() ?? fGoal;
      mealsDateKey = data['mealsDateKey'] as String? ?? todayKey;
      selectedHistoryDate = today;
      focusedHistoryMonth = DateTime(today.year, today.month, 1);
      hasActiveWorkout = data['hasActiveWorkout'] as bool? ?? false;
      workoutMinimized = data['workoutMinimized'] as bool? ?? false;
      activeWorkoutName = data['activeWorkoutName'] as String? ?? 'Yeni Antrenman';
      workoutElapsedSeconds = (data['workoutElapsedSeconds'] as num?)?.toInt() ?? 0;
      if (hasActiveWorkout) _startWorkoutTimer();

      if (data['exercises'] is List) {
        exercises = (data['exercises'] as List)
            .map((e) => WorkoutExercise.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (data['savedWorkouts'] is List) {
        savedWorkouts = (data['savedWorkouts'] as List)
            .map((e) => SavedWorkout.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (data['customRegionExercises'] is List) {
        customRegionExercises = (data['customRegionExercises'] as List)
            .map((e) => RegionExercise.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (data['acknowledgedWeightThresholds'] is Map) {
        acknowledgedWeightThresholds = (data['acknowledgedWeightThresholds'] as Map)
            .map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
      }
      if (data['meals'] is List) {
        meals = (data['meals'] as List)
            .map((e) => MealEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (data['routineMeals'] is List) {
        routineMeals = (data['routineMeals'] as List)
            .map((e) => MealEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (data['calorieHistory'] is List) {
        calorieHistory = (data['calorieHistory'] as List)
            .map((e) => CalorieHistoryDay.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        calorieHistory.sort((a, b) => b.dateKey.compareTo(a.dateKey));
      }
      if (data['historyList'] is List) {
        historyList = (data['historyList'] as List)
            .map((e) => WorkoutHistoryDay.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      // Reset daily calories/workout boost automatically when a new calendar day starts
      syncDayIfChanged();
      _scheduleMidnightReset();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'baseKcalGoal': baseKcalGoal,
        'basePGoal': basePGoal,
        'baseCGoal': baseCGoal,
        'baseFGoal': baseFGoal,
        'kcalGoal': kcalGoal,
        'pGoal': pGoal,
        'cGoal': cGoal,
        'fGoal': fGoal,
        'workoutFinishedToday': workoutFinishedToday,
        'mealsDateKey': mealsDateKey,
        'hasActiveWorkout': hasActiveWorkout,
        'workoutMinimized': workoutMinimized,
        'activeWorkoutName': activeWorkoutName,
        'workoutElapsedSeconds': workoutElapsedSeconds,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'savedWorkouts': savedWorkouts.map((e) => e.toJson()).toList(),
        'customRegionExercises': customRegionExercises.map((e) => e.toJson()).toList(),
        'acknowledgedWeightThresholds': acknowledgedWeightThresholds,
        'meals': meals.map((e) => e.toJson()).toList(),
        'routineMeals': routineMeals.map((e) => e.toJson()).toList(),
        'calorieHistory': calorieHistory.map((d) => d.toJson()).toList(),
        'historyList': historyList.map((v) => v.toJson()).toList(),
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {}
  }

  int get totalKcal => meals.fold(0, (sum, m) => sum + m.kcal);
  int get totalProtein => meals.fold(0, (sum, m) => sum + m.protein);
  int get totalCarbs => meals.fold(0, (sum, m) => sum + m.carbs);
  int get totalFat => meals.fold(0, (sum, m) => sum + m.fat);

  int get totalSets => exercises.fold(0, (sum, ex) => sum + ex.sets.length);
  int get completedSets => exercises.fold(
        0,
        (sum, ex) => sum + ex.sets.where((s) => s.done).length,
      );

  List<RegionExercise> exercisesForRegion(String regionId) {
    final base = kBodyRegions
        .firstWhere((r) => r.id == regionId, orElse: () => kBodyRegions.first)
        .exercises;
    final custom = customRegionExercises.where((e) => e.regionId == regionId);
    return [...base, ...custom];
  }

  List<WeekDayStatus> get currentWeekDays {
    final now = DateUtilsTr.dateOnly(DateTime.now());
    final dates = DateUtilsTr.currentWeekDates(now);
    return dates.map((dt) {
      final key = DateUtilsTr.toKey(dt);
      return WeekDayStatus(
        label: DateUtilsTr.shortWeekdays[dt.weekday - 1],
        dayNum: dt.day,
        done: hasWorkoutsOnDate(dt),
        isToday: key == DateUtilsTr.toKey(now),
      );
    }).toList();
  }

  bool hasWorkoutsOnDate(DateTime dt) {
    final key = DateUtilsTr.toKey(dt);
    return historyList.any((h) => h.dateKey == key);
  }

  List<WorkoutHistoryDay> workoutsForDate(DateTime dt) {
    final key = DateUtilsTr.toKey(dt);
    return historyList.where((h) => h.dateKey == key).toList();
  }

  List<WorkoutHistoryDay> get lastFiveHistoryDays =>
      historyList.take(5).toList();

  void _startWorkoutTimer() {
    _workoutTimer?.cancel();
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      workoutElapsedSeconds++;
      notifyListeners();
    });
  }

  void _stopWorkoutTimer() {
    _workoutTimer?.cancel();
    _workoutTimer = null;
  }

  String get formattedWorkoutElapsed {
    final h = (workoutElapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((workoutElapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (workoutElapsedSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void startNewWorkout([String name = 'Yeni Antrenman']) {
    hasActiveWorkout = true;
    workoutMinimized = false;
    activeWorkoutName = name.trim().isEmpty ? 'Yeni Antrenman' : name.trim();
    workoutElapsedSeconds = 0;
    exercises = [];
    stopRest();
    _startWorkoutTimer();
    _save();
    notifyListeners();
  }

  void startSavedWorkout(SavedWorkout sw) {
    hasActiveWorkout = true;
    workoutMinimized = false;
    activeWorkoutName = sw.name;
    workoutElapsedSeconds = 0;
    exercises = sw.exercises.map((e) => e.copyReset()).toList();
    stopRest();
    _startWorkoutTimer();
    _save();
    notifyListeners();
  }

  void minimizeActiveWorkout() {
    if (!hasActiveWorkout) return;
    workoutMinimized = true;
    _save();
    notifyListeners();
  }

  void resumeActiveWorkout() {
    if (!hasActiveWorkout) return;
    workoutMinimized = false;
    _save();
    notifyListeners();
  }

  void cancelActiveWorkout() {
    hasActiveWorkout = false;
    workoutMinimized = false;
    workoutElapsedSeconds = 0;
    _stopWorkoutTimer();
    exercises = [];
    stopRest();
    _save();
    notifyListeners();
  }

  void saveWorkoutTemplate(String name, List<WorkoutExercise> templateExercises) {
    final cleanName = name.trim().isEmpty ? 'Kayıtlı Antrenman' : name.trim();
    savedWorkouts.insert(
      0,
      SavedWorkout(
        id: 'sw_${DateTime.now().millisecondsSinceEpoch}',
        name: cleanName,
        exercises: templateExercises.map((e) => e.copyReset()).toList(),
      ),
    );
    _save();
    notifyListeners();
  }

  void saveHistoryToTemplates(WorkoutHistoryDay hist) {
    final parts = hist.title.split(' · ');
    final cleanTitle = parts.length > 1 ? parts.sublist(1).join(' · ').trim() : hist.title;
    final exList = hist.exercises.isNotEmpty
        ? hist.exercises.map((e) => e.copyReset()).toList()
        : hist.items
            .map((it) => WorkoutExercise(
                  name: it.name,
                  region: 'Genel',
                  meta: '',
                  sets: [WorkoutSet(prev: it.detail, kg: 20, reps: 10)],
                ))
            .toList();
    saveWorkoutTemplate(cleanTitle, exList);
  }

  void deleteHistoryWorkout(String historyId) {
    historyList.removeWhere((h) => h.id == historyId);
    _save();
    notifyListeners();
  }

  void updateHistoryDayExercises(
      String historyId, List<WorkoutExercise> updatedExercises) {
    final idx = historyList.indexWhere((h) => h.id == historyId);
    if (idx == -1) return;
    final existing = historyList[idx];

    double vol = 0;
    final items = <HistoryItem>[];
    for (final ex in updatedExercises) {
      String? firstNote;
      for (final s in ex.sets) {
        vol += s.kg * s.reps;
        if (firstNote == null && s.note.isNotEmpty) firstNote = s.note;
      }
      final first = ex.sets.first;
      final unit = ex.isTimeBased ? 'sn' : 'tkr';
      items.add(HistoryItem(
        name: ex.name,
        detail: '${ex.sets.length} set · ${_fmtKg(first.kg)} kg × ${first.reps} $unit',
        note: firstNote ?? 'Antrenman tamamlandı.',
      ));
    }

    historyList[idx] = WorkoutHistoryDay(
      id: existing.id,
      dateKey: existing.dateKey,
      day: existing.day,
      title: existing.title,
      duration: existing.duration,
      volume: '${vol.round()} kg',
      items: items,
      exercises: updatedExercises.map((e) => e.copyReset()).toList(),
    );
    _save();
    notifyListeners();
  }

  void deleteSavedWorkout(String id) {
    savedWorkouts.removeWhere((w) => w.id == id);
    _save();
    notifyListeners();
  }

  void updateSavedWorkout(
      String id, String newName, List<WorkoutExercise> updatedExercises) {
    final idx = savedWorkouts.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    final cleanName =
        newName.trim().isEmpty ? savedWorkouts[idx].name : newName.trim();
    savedWorkouts[idx] = SavedWorkout(
      id: id,
      name: cleanName,
      exercises: updatedExercises.map((e) => e.copyReset()).toList(),
    );
    _save();
    notifyListeners();
  }

  void addCustomExerciseToLibrary({
    required String regionId,
    required String regionName,
    required String name,
    required int setCount,
    required int reps,
    required double kg,
    bool isTimeBased = false,
    bool alsoAddToActiveWorkout = true,
  }) {
    final custom = RegionExercise(
      regionId: regionId,
      name: name.trim(),
      equipment: '$regionName · Custom',
      defaultKg: kg,
      defaultSets: setCount,
      defaultReps: reps,
      isTimeBased: isTimeBased,
      isCustom: true,
    );
    customRegionExercises.add(custom);
    if (alsoAddToActiveWorkout && hasActiveWorkout) {
      addExercise(
        name: custom.name,
        region: regionName,
        meta: custom.equipment,
        setCount: setCount,
        reps: reps,
        kg: kg,
        isTimeBased: isTimeBased,
      );
    } else {
      _save();
      notifyListeners();
    }
  }

  void deleteCustomExercise(RegionExercise ex) {
    customRegionExercises.removeWhere(
      (e) => e.isCustom && e.regionId == ex.regionId && e.name == ex.name,
    );
    _save();
    notifyListeners();
  }

  double acknowledgedThresholdFor(String exerciseName) =>
      acknowledgedWeightThresholds[exerciseName.toLowerCase()] ?? 0;

  void acknowledgeWeightThreshold(String exerciseName, double threshold) {
    final key = exerciseName.toLowerCase();
    final current = acknowledgedWeightThresholds[key] ?? 0;
    if (threshold > current) {
      acknowledgedWeightThresholds[key] = threshold;
      _save();
      notifyListeners();
    }
  }

  void toggleSetDone(int exIndex, int setIndex) {
    final set = exercises[exIndex].sets[setIndex];
    set.done = !set.done;
    if (set.done) startRest(90);
    _save();
    notifyListeners();
  }

  void updateSetKg(int exIndex, int setIndex, double kg) {
    exercises[exIndex].sets[setIndex].kg = kg < 0 ? 0 : kg;
    _save();
    notifyListeners();
  }

  void updateSetReps(int exIndex, int setIndex, int reps) {
    exercises[exIndex].sets[setIndex].reps = reps < 1 ? 1 : reps;
    _save();
    notifyListeners();
  }

  void updateSetNote(int exIndex, int setIndex, String note) {
    exercises[exIndex].sets[setIndex].note = note.trim();
    _save();
    notifyListeners();
  }

  void addSet(int exIndex) {
    final sets = exercises[exIndex].sets;
    final last = sets.last;
    sets.add(WorkoutSet(prev: last.prev, kg: last.kg, reps: last.reps));
    _save();
    notifyListeners();
  }

  void removeSetAt(int exIndex, int setIndex) {
    final sets = exercises[exIndex].sets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    if (sets.length <= 1) {
      exercises.removeAt(exIndex);
    } else {
      sets.removeAt(setIndex);
    }
    _save();
    notifyListeners();
  }

  void addExercise({
    required String name,
    required String region,
    required String meta,
    required int setCount,
    required int reps,
    required double kg,
    bool isTimeBased = false,
    List<WorkoutSet>? customSets,
  }) {
    final unit = isTimeBased ? 'sn' : 'tkr';
    final sets = customSets ??
        List.generate(
          setCount.clamp(1, 12),
          (_) => WorkoutSet(
            prev: 'New (${_fmtKg(kg)} kg × $reps $unit)',
            kg: kg,
            reps: reps,
          ),
        );
    exercises.add(WorkoutExercise(
      name: name,
      region: region,
      meta: meta,
      isTimeBased: isTimeBased,
      sets: sets,
    ));
    _save();
    notifyListeners();
  }

  void removeExercise(int exIndex) {
    exercises.removeAt(exIndex);
    _save();
    notifyListeners();
  }

  double finishWorkout() {
    double vol = 0;
    final items = <HistoryItem>[];
    final completedExercises = <WorkoutExercise>[];

    for (final ex in exercises) {
      final doneSets = ex.sets.where((s) => s.done).toList();
      if (doneSets.isEmpty) continue;

      String? firstNote;
      for (final s in doneSets) {
        vol += s.kg * s.reps;
        if (firstNote == null && s.note.isNotEmpty) firstNote = s.note;
      }
      final first = doneSets.first;
      final unit = ex.isTimeBased ? 'sn' : 'tkr';
      items.add(HistoryItem(
        name: ex.name,
        detail: '${doneSets.length} set · ${_fmtKg(first.kg)} kg × ${first.reps} $unit',
        note: firstNote ?? 'Antrenman tamamlandı.',
      ));
      completedExercises.add(WorkoutExercise(
        name: ex.name,
        region: ex.region,
        meta: ex.meta,
        isTimeBased: ex.isTimeBased,
        sets: doneSets.map((s) => s.copyReset()).toList(),
      ));
    }

    final now = DateUtilsTr.dateOnly(DateTime.now());
    final todayKey = DateUtilsTr.toKey(now);

    if (!workoutFinishedToday) {
      workoutFinishedToday = true;
    }

    historyList.insert(
      0,
      WorkoutHistoryDay(
        id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
        dateKey: todayKey,
        day: now.day,
        title: '${DateUtilsTr.formatDayMonthWeekday(now)} · $activeWorkoutName',
        duration: formattedWorkoutElapsed,
        volume: '${vol.round()} kg',
        items: items,
        exercises: completedExercises,
      ),
    );
    selectedHistoryDate = now;
    focusedHistoryMonth = DateTime(now.year, now.month, 1);
    hasActiveWorkout = false;
    workoutMinimized = false;
    workoutElapsedSeconds = 0;
    _stopWorkoutTimer();
    exercises = [];
    stopRest();
    _save();
    notifyListeners();
    return vol;
  }

  void selectHistoryDate(DateTime dt) {
    selectedHistoryDate = DateUtilsTr.dateOnly(dt);
    notifyListeners();
  }

  void shiftHistoryMonth(int deltaMonths) {
    focusedHistoryMonth = DateTime(
      focusedHistoryMonth.year,
      focusedHistoryMonth.month + deltaMonths,
      1,
    );
    notifyListeners();
  }

  bool syncDayIfChanged({DateTime? nowOverride}) {
    final now = nowOverride ?? DateTime.now();
    final today = DateUtilsTr.dateOnly(now);
    final todayKey = DateUtilsTr.toKey(today);
    if (mealsDateKey == todayKey) return false;

    if (mealsDateKey.isNotEmpty && meals.isNotEmpty) {
      _upsertCalorieHistory(
        CalorieHistoryDay(
          dateKey: mealsDateKey,
          kcalGoal: kcalGoal,
          meals: List<MealEntry>.from(meals),
        ),
      );
    }
    mealsDateKey = todayKey;
    meals = [];
    kcalGoal = baseKcalGoal;
    pGoal = basePGoal;
    cGoal = baseCGoal;
    fGoal = baseFGoal;
    workoutFinishedToday = false;
    selectedHistoryDate = today;
    focusedHistoryMonth = DateTime(today.year, today.month, 1);
    _save();
    notifyListeners();
    return true;
  }

  void onAppResumed() {
    syncDayIfChanged();
    _scheduleMidnightReset();
  }

  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      syncDayIfChanged();
      _scheduleMidnightReset();
    });
  }

  void addMeal(MealEntry meal) {
    syncDayIfChanged();
    meals.add(meal);
    _save();
    notifyListeners();
  }

  void updateNutritionGoals({
    required int kcal,
    required int protein,
    required int carbs,
    required int fat,
  }) {
    baseKcalGoal = kcal.clamp(800, 10000);
    basePGoal = protein.clamp(10, 500);
    baseCGoal = carbs.clamp(10, 1000);
    baseFGoal = fat.clamp(10, 400);
    kcalGoal = baseKcalGoal;
    pGoal = basePGoal;
    cGoal = baseCGoal;
    fGoal = baseFGoal;
    _save();
    notifyListeners();
  }

  void removeMealAt(int index) {
    if (index < 0 || index >= meals.length) return;
    meals.removeAt(index);
    _save();
    notifyListeners();
  }

  void updateMealAt(int index, MealEntry updated) {
    if (index < 0 || index >= meals.length) return;
    meals[index] = updated;
    _save();
    notifyListeners();
  }

  void addRoutineMeal(MealEntry meal) {
    routineMeals.add(meal);
    _save();
    notifyListeners();
  }

  void removeRoutineMealAt(int index) {
    if (index < 0 || index >= routineMeals.length) return;
    routineMeals.removeAt(index);
    _save();
    notifyListeners();
  }

  void updateRoutineMealAt(int index, MealEntry updated) {
    if (index < 0 || index >= routineMeals.length) return;
    routineMeals[index] = updated;
    _save();
    notifyListeners();
  }

  void cycleSetType(int exIndex, int setIndex) {
    if (exIndex < 0 || exIndex >= exercises.length) return;
    final sets = exercises[exIndex].sets;
    if (setIndex < 0 || setIndex >= sets.length) return;
    const order = ['normal', 'warmup', 'drop', 'failure'];
    final cur = order.indexOf(sets[setIndex].setType);
    sets[setIndex].setType = order[(cur + 1) % order.length];
    _save();
    notifyListeners();
  }

  void updateExerciseNote(int exIndex, String note) {
    if (exIndex < 0 || exIndex >= exercises.length) return;
    exercises[exIndex].note = note.trim();
    _save();
    notifyListeners();
  }

  ExerciseRecord? recordForExercise(String exerciseName) {
    final target = exerciseName.trim().toLowerCase();
    double maxKg = 0;
    int repsAtMax = 0;
    double best1RM = 0;
    int totalSets = 0;
    String lastDate = '';

    for (final day in historyList) {
      for (final ex in day.exercises) {
        if (ex.name.trim().toLowerCase() != target) continue;
        for (final s in ex.sets) {
          totalSets++;
          if (s.kg > maxKg || (s.kg == maxKg && s.reps > repsAtMax)) {
            maxKg = s.kg;
            repsAtMax = s.reps;
          }
          if (s.kg > 0) {
            final est = s.reps <= 1 ? s.kg : s.kg * (1 + s.reps / 30.0);
            if (est > best1RM) best1RM = est;
          }
        }
        if (lastDate.isEmpty || day.dateKey.compareTo(lastDate) > 0) {
          lastDate = day.dateKey;
        }
      }
    }
    if (totalSets == 0) return null;
    return ExerciseRecord(
      exerciseName: exerciseName,
      maxKg: maxKg,
      repsAtMaxKg: repsAtMax,
      bestEstimated1RM: best1RM,
      totalSets: totalSets,
      lastDateKey: lastDate,
    );
  }

  bool isNewPrSet(String exerciseName, WorkoutSet s) {
    if (!s.done || s.kg <= 0) return false;
    final rec = recordForExercise(exerciseName);
    if (rec == null) return true;
    return s.kg > rec.maxKg || (s.kg == rec.maxKg && s.reps > rec.repsAtMaxKg);
  }

  void _upsertCalorieHistory(CalorieHistoryDay entry) {
    calorieHistory.removeWhere((d) => d.dateKey == entry.dateKey);
    calorieHistory.add(entry);
    calorieHistory.sort((a, b) => b.dateKey.compareTo(a.dateKey));
  }

  void archiveMealsForDate(String dateKey, List<MealEntry> dayMeals, {int? goal}) {
    if (dateKey.isEmpty || dayMeals.isEmpty) return;
    _upsertCalorieHistory(
      CalorieHistoryDay(
        dateKey: dateKey,
        kcalGoal: goal ?? kcalGoal,
        meals: List<MealEntry>.from(dayMeals),
      ),
    );
    _save();
    notifyListeners();
  }

  void startRest(int seconds) {
    restSecondsLeft = seconds;
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (restSecondsLeft <= 1) {
        stopRest();
      } else {
        restSecondsLeft--;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void addRest(int seconds) {
    restSecondsLeft += seconds;
    notifyListeners();
  }

  void stopRest() {
    _restTimer?.cancel();
    _restTimer = null;
    restSecondsLeft = 0;
    notifyListeners();
  }

  Future<void> resetAll() async {
    stopRest();
    _seedDefaults();
    await _save();
    notifyListeners();
  }

  static String _fmtKg(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  void dispose() {
    _restTimer?.cancel();
    _workoutTimer?.cancel();
    _midnightTimer?.cancel();
    super.dispose();
  }
}
