class WorkoutSet {
  String prev;
  double kg;
  int reps;
  bool done;
  String note;
  String setType; // 'normal', 'warmup', 'drop', 'failure'

  WorkoutSet({
    required this.prev,
    required this.kg,
    required this.reps,
    this.done = false,
    this.note = '',
    this.setType = 'normal',
  });

  WorkoutSet copyReset() => WorkoutSet(
        prev: '${kg == kg.roundToDouble() ? kg.toInt() : kg} kg × $reps',
        kg: kg,
        reps: reps,
        setType: setType,
      );

  Map<String, dynamic> toJson() => {
        'prev': prev,
        'kg': kg,
        'reps': reps,
        'done': done,
        'note': note,
        'setType': setType,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
        prev: json['prev'] as String? ?? '-',
        kg: (json['kg'] as num?)?.toDouble() ?? 0,
        reps: (json['reps'] as num?)?.toInt() ?? 10,
        done: json['done'] as bool? ?? false,
        note: json['note'] as String? ?? '',
        setType: json['setType'] as String? ?? 'normal',
      );
}

class WorkoutExercise {
  final String name;
  final String region;
  final String meta;
  final bool isTimeBased;
  String note;
  final List<WorkoutSet> sets;

  WorkoutExercise({
    required this.name,
    required this.region,
    required this.meta,
    this.isTimeBased = false,
    this.note = '',
    required this.sets,
  });

  WorkoutExercise copyReset() => WorkoutExercise(
        name: name,
        region: region,
        meta: meta,
        isTimeBased: isTimeBased,
        note: note,
        sets: sets.map((s) => s.copyReset()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'region': region,
        'meta': meta,
        'isTimeBased': isTimeBased,
        'note': note,
        'sets': sets.map((s) => s.toJson()).toList(),
      };

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) => WorkoutExercise(
        name: json['name'] as String? ?? '',
        region: json['region'] as String? ?? 'Genel',
        meta: json['meta'] as String? ?? '',
        isTimeBased: json['isTimeBased'] as bool? ?? false,
        note: json['note'] as String? ?? '',
        sets: ((json['sets'] as List?) ?? [])
            .map((e) => WorkoutSet.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class ExerciseRecord {
  final String exerciseName;
  final double maxKg;
  final int repsAtMaxKg;
  final double bestEstimated1RM;
  final int totalSets;
  final String lastDateKey;

  const ExerciseRecord({
    required this.exerciseName,
    required this.maxKg,
    required this.repsAtMaxKg,
    required this.bestEstimated1RM,
    required this.totalSets,
    required this.lastDateKey,
  });
}

class SavedWorkout {
  final String id;
  final String name;
  final List<WorkoutExercise> exercises;

  const SavedWorkout({
    required this.id,
    required this.name,
    required this.exercises,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory SavedWorkout.fromJson(Map<String, dynamic> json) => SavedWorkout(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        exercises: ((json['exercises'] as List?) ?? [])
            .map((e) => WorkoutExercise.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class MealEntry {
  final String name;
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;

  const MealEntry({
    required this.name,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'kcal': kcal,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        name: json['name'] as String? ?? '',
        kcal: (json['kcal'] as num?)?.toInt() ?? 0,
        protein: (json['protein'] as num?)?.toInt() ?? 0,
        carbs: (json['carbs'] as num?)?.toInt() ?? 0,
        fat: (json['fat'] as num?)?.toInt() ?? 0,
      );
}

class CalorieHistoryDay {
  final String dateKey;
  final int kcalGoal;
  final List<MealEntry> meals;

  const CalorieHistoryDay({
    required this.dateKey,
    required this.kcalGoal,
    required this.meals,
  });

  int get totalKcal => meals.fold(0, (s, m) => s + m.kcal);
  int get totalProtein => meals.fold(0, (s, m) => s + m.protein);
  int get totalCarbs => meals.fold(0, (s, m) => s + m.carbs);
  int get totalFat => meals.fold(0, (s, m) => s + m.fat);

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'kcalGoal': kcalGoal,
        'meals': meals.map((m) => m.toJson()).toList(),
      };

  factory CalorieHistoryDay.fromJson(Map<String, dynamic> json) =>
      CalorieHistoryDay(
        dateKey: json['dateKey'] as String? ?? '',
        kcalGoal: (json['kcalGoal'] as num?)?.toInt() ?? 2400,
        meals: ((json['meals'] as List?) ?? [])
            .map((e) => MealEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class HistoryItem {
  final String name;
  final String detail;
  final String note;

  const HistoryItem({
    required this.name,
    required this.detail,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'detail': detail,
        'note': note,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        name: json['name'] as String? ?? '',
        detail: json['detail'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

class WorkoutHistoryDay {
  final String id;
  final String dateKey;
  final int day;
  final String title;
  final String duration;
  final String volume;
  final List<HistoryItem> items;
  final List<WorkoutExercise> exercises;

  const WorkoutHistoryDay({
    required this.id,
    required this.dateKey,
    required this.day,
    required this.title,
    required this.duration,
    required this.volume,
    required this.items,
    this.exercises = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateKey': dateKey,
        'day': day,
        'title': title,
        'duration': duration,
        'volume': volume,
        'items': items.map((i) => i.toJson()).toList(),
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutHistoryDay.fromJson(Map<String, dynamic> json) {
    final dayVal = (json['day'] as num?)?.toInt() ?? 1;
    final dk = json['dateKey'] as String? ??
        '2026-12-${dayVal.toString().padLeft(2, '0')}';
    return WorkoutHistoryDay(
      id: json['id'] as String? ?? 'h_$dayVal',
      dateKey: dk,
      day: dayVal,
      title: json['title'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      volume: json['volume'] as String? ?? '',
      items: ((json['items'] as List?) ?? [])
          .map((e) => HistoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      exercises: ((json['exercises'] as List?) ?? [])
          .map((e) => WorkoutExercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class RegionExercise {
  final String regionId;
  final String name;
  final String equipment;
  final double defaultKg;
  final int defaultSets;
  final int defaultReps;
  final bool isTimeBased;
  final bool isCustom;

  const RegionExercise({
    this.regionId = '',
    required this.name,
    required this.equipment,
    this.defaultKg = 20,
    this.defaultSets = 3,
    this.defaultReps = 10,
    this.isTimeBased = false,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'regionId': regionId,
        'name': name,
        'equipment': equipment,
        'defaultKg': defaultKg,
        'defaultSets': defaultSets,
        'defaultReps': defaultReps,
        'isTimeBased': isTimeBased,
        'isCustom': isCustom,
      };

  factory RegionExercise.fromJson(Map<String, dynamic> json) => RegionExercise(
        regionId: json['regionId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        equipment: json['equipment'] as String? ?? 'Özel',
        defaultKg: (json['defaultKg'] as num?)?.toDouble() ?? 20,
        defaultSets: (json['defaultSets'] as num?)?.toInt() ?? 3,
        defaultReps: (json['defaultReps'] as num?)?.toInt() ?? 10,
        isTimeBased: json['isTimeBased'] as bool? ?? false,
        isCustom: json['isCustom'] as bool? ?? true,
      );
}

class BodyRegion {
  final String id;
  final String name;
  final String subtitle;
  final String emoji;
  final String parentGroup;
  final List<RegionExercise> exercises;

  const BodyRegion({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.emoji,
    this.parentGroup = '',
    required this.exercises,
  });
}
