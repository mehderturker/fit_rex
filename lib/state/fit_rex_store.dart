import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/body_regions_data.dart';
import '../models/fit_rex_models.dart';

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
  static const _storageKey = 'fit_rex_local_state_v2';

  int kcalGoal = 2400;
  int pGoal = 160;
  int cGoal = 260;
  int fGoal = 80;
  bool workoutFinished = false;
  int selectedHistoryDay = 23;

  bool hasActiveWorkout = false;
  bool workoutMinimized = false;
  String activeWorkoutName = 'Yeni Antrenman';
  int workoutElapsedSeconds = 0;
  Timer? _workoutTimer;
  List<WorkoutExercise> exercises = [];

  List<SavedWorkout> savedWorkouts = [];
  List<RegionExercise> customRegionExercises = [];
  Map<String, double> acknowledgedWeightThresholds = {};
  List<WeekDayStatus> weekDays = [];
  List<MealEntry> meals = [];
  List<WorkoutHistoryDay> historyList = [];

  int restSecondsLeft = 0;
  Timer? _restTimer;

  FitRexStore() {
    _seedDefaults();
  }

  void _seedDefaults() {
    kcalGoal = 2400;
    pGoal = 160;
    cGoal = 260;
    fGoal = 80;
    workoutFinished = false;
    selectedHistoryDay = 23;
    hasActiveWorkout = false;
    workoutMinimized = false;
    activeWorkoutName = 'Yeni Antrenman';
    workoutElapsedSeconds = 0;
    _workoutTimer?.cancel();
    exercises = [];
    customRegionExercises = [];
    acknowledgedWeightThresholds = {};

    weekDays = [
      WeekDayStatus(label: 'Pzt', dayNum: 21, done: true),
      WeekDayStatus(label: 'Sal', dayNum: 22, done: true),
      WeekDayStatus(label: 'Çar', dayNum: 23, done: true),
      WeekDayStatus(label: 'Per', dayNum: 24, done: false, isToday: true),
      WeekDayStatus(label: 'Cum', dayNum: 25, done: false),
      WeekDayStatus(label: 'Cmt', dayNum: 26, done: false),
      WeekDayStatus(label: 'Paz', dayNum: 27, done: false),
    ];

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

    historyList = [
      WorkoutHistoryDay(
        id: 'seed_23',
        day: 23,
        title: '23 Aralık, Çarşamba · Leg Day',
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
        id: 'seed_22',
        day: 22,
        title: '22 Aralık, Salı · Push Day',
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
        id: 'seed_21',
        day: 21,
        title: '21 Aralık, Pazartesi · Upper Body',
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
        id: 'seed_18',
        day: 18,
        title: '18 Aralık, Cuma · Full Body',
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
      kcalGoal = (data['kcalGoal'] as num?)?.toInt() ?? 2400;
      pGoal = (data['pGoal'] as num?)?.toInt() ?? 160;
      cGoal = (data['cGoal'] as num?)?.toInt() ?? 260;
      fGoal = (data['fGoal'] as num?)?.toInt() ?? 80;
      workoutFinished = data['workoutFinished'] as bool? ?? false;
      selectedHistoryDay = (data['selectedHistoryDay'] as num?)?.toInt() ?? 23;
      hasActiveWorkout = data['hasActiveWorkout'] as bool? ?? false;
      workoutMinimized = data['workoutMinimized'] as bool? ?? false;
      activeWorkoutName = data['activeWorkoutName'] as String? ?? 'Yeni Antrenman';
      workoutElapsedSeconds = (data['workoutElapsedSeconds'] as num?)?.toInt() ?? 0;
      if (hasActiveWorkout) _startWorkoutTimer();

      if (data['weekDays'] is List) {
        weekDays = (data['weekDays'] as List)
            .map((e) => WeekDayStatus.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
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
      if (data['historyList'] is List) {
        historyList = (data['historyList'] as List)
            .map((e) => WorkoutHistoryDay.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else if (data['history'] is Map) {
        historyList = (data['history'] as Map)
            .values
            .map((v) => WorkoutHistoryDay.fromJson(Map<String, dynamic>.from(v as Map)))
            .toList()
          ..sort((a, b) => b.day.compareTo(a.day));
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'kcalGoal': kcalGoal,
        'pGoal': pGoal,
        'cGoal': cGoal,
        'fGoal': fGoal,
        'workoutFinished': workoutFinished,
        'selectedHistoryDay': selectedHistoryDay,
        'hasActiveWorkout': hasActiveWorkout,
        'workoutMinimized': workoutMinimized,
        'activeWorkoutName': activeWorkoutName,
        'workoutElapsedSeconds': workoutElapsedSeconds,
        'weekDays': weekDays.map((e) => e.toJson()).toList(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'savedWorkouts': savedWorkouts.map((e) => e.toJson()).toList(),
        'customRegionExercises': customRegionExercises.map((e) => e.toJson()).toList(),
        'acknowledgedWeightThresholds': acknowledgedWeightThresholds,
        'meals': meals.map((e) => e.toJson()).toList(),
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

  bool hasWorkoutsOnDay(int day) => historyList.any((h) => h.day == day);

  List<WorkoutHistoryDay> workoutsForDay(int day) =>
      historyList.where((h) => h.day == day).toList();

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
  }) {
    final unit = isTimeBased ? 'sn' : 'tkr';
    final sets = List.generate(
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

    if (!workoutFinished) {
      workoutFinished = true;
      kcalGoal += 350;
      pGoal += 20;
      for (final d in weekDays) {
        if (d.isToday) d.done = true;
      }
    }

    historyList.insert(
      0,
      WorkoutHistoryDay(
        id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
        day: 24,
        title: '24 Aralık, Perşembe · $activeWorkoutName',
        duration: formattedWorkoutElapsed,
        volume: '${vol.round()} kg',
        items: items,
        exercises: completedExercises,
      ),
    );
    selectedHistoryDay = 24;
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

  void selectHistoryDay(int day) {
    selectedHistoryDay = day;
    notifyListeners();
  }

  void addMeal(MealEntry meal) {
    meals.add(meal);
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
    super.dispose();
  }
}
