import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ExerciseMotionType {
  benchPress,
  inclinePress,
  chestFly,
  pushUp,
  dips,
  squat,
  deadlift,
  lunge,
  legExtension,
  legCurl,
  calfRaise,
  hipThrust,
  bentOverRow,
  latPulldown,
  pullUp,
  seatedRow,
  overheadPress,
  lateralRaise,
  frontRaise,
  bicepsCurl,
  tricepsPushdown,
  skullCrusher,
  plank,
  crunch,
  legRaise,
}

enum _MuscleZone {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  legs,
  core,
}

enum MuscleTier {
  none,
  stabilizer,
  secondary,
  primary,
}

enum _BodySegment {
  upperTorso,
  lowerTorso,
  shoulderCap,
  upperArm,
  forearm,
  thigh,
  calf,
}

class MuscleActivation {
  final List<String> primary;
  final List<String> secondary;
  final List<String> stabilizer;
  final Map<_BodySegment, MuscleTier> segments;

  const MuscleActivation({
    required this.primary,
    this.secondary = const [],
    this.stabilizer = const [],
    required this.segments,
  });

  MuscleTier tierFor(_BodySegment seg) => segments[seg] ?? MuscleTier.none;
}

class ExerciseMotionSpec {
  final ExerciseMotionType motion;
  final _MuscleZone zone;
  final _EquipType equip;
  final String formTip;
  final MuscleActivation activation;

  const ExerciseMotionSpec({
    required this.motion,
    required this.zone,
    required this.equip,
    required this.formTip,
    this.activation = const MuscleActivation(primary: [], segments: {}),
  });

  String get equipLabel {
    switch (equip) {
      case _EquipType.barbell:
        return 'BARBELL';
      case _EquipType.dumbbell:
        return 'DUMBBELL';
      case _EquipType.cable:
        return 'CABLE';
      case _EquipType.machine:
        return 'MAKİNE';
      case _EquipType.bodyweight:
        return 'VÜCUT AĞIRLIĞI';
      case _EquipType.pullupBar:
        return 'BARFİKS BARI';
    }
  }

  String get zoneLabel {
    switch (zone) {
      case _MuscleZone.chest:
        return 'Göğüs';
      case _MuscleZone.back:
        return 'Sırt';
      case _MuscleZone.shoulders:
        return 'Omuz';
      case _MuscleZone.biceps:
        return 'Ön Kol (Biceps)';
      case _MuscleZone.triceps:
        return 'Arka Kol (Triceps)';
      case _MuscleZone.legs:
        return 'Bacak & Kalça';
      case _MuscleZone.core:
        return 'Karın (Core)';
    }
  }
}

enum _EquipType {
  barbell,
  dumbbell,
  cable,
  machine,
  bodyweight,
  pullupBar,
}

ExerciseMotionSpec classifyExerciseMotion(String name, String region) {
  final spec = _classifyRaw(name, region);
  return ExerciseMotionSpec(
    motion: spec.motion,
    zone: spec.zone,
    equip: spec.equip,
    formTip: spec.formTip,
    activation: _activationFor(spec.motion, spec.zone, name),
  );
}

MuscleActivation _activationFor(
  ExerciseMotionType motion,
  _MuscleZone zone,
  String name,
) {
  final n = name.toLowerCase();
  switch (motion) {
    case ExerciseMotionType.benchPress:
    case ExerciseMotionType.pushUp:
      return const MuscleActivation(
        primary: ['Göğüs'],
        secondary: ['Ön Omuz', 'Arka Kol'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.inclinePress:
      return const MuscleActivation(
        primary: ['Üst Göğüs'],
        secondary: ['Ön Omuz', 'Arka Kol'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.chestFly:
      if (zone == _MuscleZone.shoulders || n.contains('reverse')) {
        return const MuscleActivation(
          primary: ['Arka Omuz'],
          secondary: ['Orta Sırt'],
          stabilizer: ['Karın'],
          segments: {
            _BodySegment.shoulderCap: MuscleTier.primary,
            _BodySegment.upperTorso: MuscleTier.secondary,
            _BodySegment.lowerTorso: MuscleTier.stabilizer,
          },
        );
      }
      return const MuscleActivation(
        primary: ['Göğüs'],
        secondary: ['Ön Omuz'],
        stabilizer: ['Ön Kol (Biceps)', 'Karın'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.upperArm: MuscleTier.stabilizer,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.dips:
      if (zone == _MuscleZone.triceps) {
        return const MuscleActivation(
          primary: ['Arka Kol (Triceps)'],
          secondary: ['Ön Omuz', 'Alt Göğüs'],
          stabilizer: ['Karın'],
          segments: {
            _BodySegment.upperArm: MuscleTier.primary,
            _BodySegment.shoulderCap: MuscleTier.secondary,
            _BodySegment.upperTorso: MuscleTier.secondary,
            _BodySegment.lowerTorso: MuscleTier.stabilizer,
          },
        );
      }
      return const MuscleActivation(
        primary: ['Alt Göğüs'],
        secondary: ['Arka Kol', 'Ön Omuz'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.squat:
      return const MuscleActivation(
        primary: ['Ön Bacak', 'Kalça'],
        secondary: ['Arka Bacak', 'Alt Sırt'],
        stabilizer: ['Karın', 'Baldır'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.secondary,
          _BodySegment.calf: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.deadlift:
      return const MuscleActivation(
        primary: ['Arka Bacak', 'Kalça', 'Alt Sırt'],
        secondary: ['Üst Sırt', 'Ön Bacak'],
        stabilizer: ['Karın', 'Ön Kol (Kavrama)'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.primary,
          _BodySegment.upperTorso: MuscleTier.secondary,
          _BodySegment.forearm: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.lunge:
      return const MuscleActivation(
        primary: ['Ön Bacak', 'Kalça'],
        secondary: ['Arka Bacak'],
        stabilizer: ['Karın', 'Baldır'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
          _BodySegment.calf: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.hipThrust:
      return const MuscleActivation(
        primary: ['Kalça'],
        secondary: ['Arka Bacak'],
        stabilizer: ['Karın', 'Ön Bacak'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.legExtension:
      return const MuscleActivation(
        primary: ['Ön Bacak (Quadriceps)'],
        secondary: [],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.legCurl:
      return const MuscleActivation(
        primary: ['Arka Bacak (Hamstrings)'],
        secondary: ['Baldır'],
        stabilizer: ['Kalça'],
        segments: {
          _BodySegment.thigh: MuscleTier.primary,
          _BodySegment.calf: MuscleTier.secondary,
        },
      );
    case ExerciseMotionType.calfRaise:
      return const MuscleActivation(
        primary: ['Baldır'],
        secondary: [],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.calf: MuscleTier.primary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.bentOverRow:
      return const MuscleActivation(
        primary: ['Orta & Geniş Sırt'],
        secondary: ['Ön Kol (Biceps)', 'Arka Omuz'],
        stabilizer: ['Alt Sırt', 'Karın', 'Arka Bacak'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
          _BodySegment.thigh: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.latPulldown:
    case ExerciseMotionType.pullUp:
      return const MuscleActivation(
        primary: ['Geniş Sırt (Latissimus)'],
        secondary: ['Ön Kol (Biceps)', 'Arka Omuz'],
        stabilizer: ['Karın', 'Ön Kol (Kavrama)'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.forearm: MuscleTier.stabilizer,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.seatedRow:
      return const MuscleActivation(
        primary: ['Orta Sırt'],
        secondary: ['Ön Kol (Biceps)', 'Arka Omuz'],
        stabilizer: ['Alt Sırt', 'Karın'],
        segments: {
          _BodySegment.upperTorso: MuscleTier.primary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.overheadPress:
      return const MuscleActivation(
        primary: ['Ön & Yan Omuz'],
        secondary: ['Arka Kol (Triceps)', 'Üst Göğüs'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.shoulderCap: MuscleTier.primary,
          _BodySegment.upperArm: MuscleTier.secondary,
          _BodySegment.upperTorso: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.lateralRaise:
      return const MuscleActivation(
        primary: ['Yan Omuz'],
        secondary: ['Üst Trapez'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.shoulderCap: MuscleTier.primary,
          _BodySegment.upperTorso: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.frontRaise:
      return const MuscleActivation(
        primary: ['Ön Omuz'],
        secondary: ['Üst Göğüs', 'Yan Omuz'],
        stabilizer: ['Karın'],
        segments: {
          _BodySegment.shoulderCap: MuscleTier.primary,
          _BodySegment.upperTorso: MuscleTier.secondary,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.bicepsCurl:
      return const MuscleActivation(
        primary: ['Ön Kol (Biceps)'],
        secondary: ['Ön Kol (Brachioradialis)'],
        stabilizer: ['Ön Omuz', 'Karın'],
        segments: {
          _BodySegment.upperArm: MuscleTier.primary,
          _BodySegment.forearm: MuscleTier.secondary,
          _BodySegment.shoulderCap: MuscleTier.stabilizer,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.tricepsPushdown:
    case ExerciseMotionType.skullCrusher:
      return const MuscleActivation(
        primary: ['Arka Kol (Triceps)'],
        secondary: [],
        stabilizer: ['Ön Omuz', 'Karın'],
        segments: {
          _BodySegment.upperArm: MuscleTier.primary,
          _BodySegment.shoulderCap: MuscleTier.stabilizer,
          _BodySegment.lowerTorso: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.plank:
      return const MuscleActivation(
        primary: ['Karın & Core'],
        secondary: ['Ön Omuz', 'Kalça'],
        stabilizer: ['Ön Bacak', 'Alt Sırt'],
        segments: {
          _BodySegment.lowerTorso: MuscleTier.primary,
          _BodySegment.shoulderCap: MuscleTier.secondary,
          _BodySegment.thigh: MuscleTier.stabilizer,
        },
      );
    case ExerciseMotionType.crunch:
    case ExerciseMotionType.legRaise:
      return const MuscleActivation(
        primary: ['Karın (Rectus Abdominis)'],
        secondary: ['Kalça Fleksörleri'],
        stabilizer: ['Alt Sırt'],
        segments: {
          _BodySegment.lowerTorso: MuscleTier.primary,
          _BodySegment.thigh: MuscleTier.secondary,
        },
      );
  }
}

ExerciseMotionSpec _classifyRaw(String name, String region) {
  final n = name.toLowerCase();
  final r = region.toLowerCase();

  final _EquipType equip = n.contains('cable') ||
          n.contains('pulldown') ||
          n.contains('pushdown') ||
          n.contains('crossover') ||
          n.contains('face pull') ||
          n.contains('bayesian') ||
          n.contains('pallof') ||
          n.contains('woodchopper')
      ? _EquipType.cable
      : (n.contains('pull-up') ||
              n.contains('chin-up') ||
              n.contains('hanging'))
          ? _EquipType.pullupBar
          : (n.contains('machine') ||
                  n.contains('smith') ||
                  n.contains('pec deck') ||
                  n.contains('leg press') ||
                  n.contains('hack squat') ||
                  n.contains('leg extension') ||
                  n.contains('leg curl') ||
                  n.contains('abduction') ||
                  n.contains('adduction') ||
                  n.contains('captain'))
              ? _EquipType.machine
              : (n.contains('dumbbell') ||
                      n.contains('arnold') ||
                      n.contains('hammer') ||
                      n.contains('concentration') ||
                      n.contains('zottman') ||
                      n.contains('kickback') ||
                      n.contains('kettlebell') ||
                      n.contains('goblet') ||
                      n.contains('tate'))
                  ? _EquipType.dumbbell
                  : (n.contains('push-up') ||
                          n.contains('plank') ||
                          n.contains('crunch') ||
                          n.contains('sit-up') ||
                          n.contains('dips') ||
                          n.contains('bodyweight') ||
                          n.contains('mountain') ||
                          n.contains('dead bug') ||
                          n.contains('bird dog') ||
                          n.contains('hollow') ||
                          n.contains('superman') ||
                          n.contains('wall sit') ||
                          n.contains('box jump') ||
                          n.contains('flutter') ||
                          n.contains('scissor') ||
                          n.contains('v-up') ||
                          n.contains('dragon flag') ||
                          n.contains('nordic') ||
                          n.contains('pistol'))
                      ? _EquipType.bodyweight
                      : _EquipType.barbell;

  // Chest
  if (n.contains('push-up')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.pushUp,
      zone: _MuscleZone.chest,
      equip: _EquipType.bodyweight,
      formTip: 'Gövdeyi düz bir çizgide tutun, göğsü yere yaklaştırıp itin.',
    );
  }
  if (n.contains('dips') || n.contains('dip')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.dips,
      zone: r.contains('triceps') ? _MuscleZone.triceps : _MuscleZone.chest,
      equip: _EquipType.bodyweight,
      formTip: 'Omuzları aşağıda sabitleyin, dirsekleri kontrollü büküp itin.',
    );
  }
  if (n.contains('fly') || n.contains('pec deck') || n.contains('crossover')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.chestFly,
      zone: r.contains('omuz') || n.contains('reverse')
          ? _MuscleZone.shoulders
          : _MuscleZone.chest,
      equip: equip,
      formTip: 'Dirsekleri hafif kırık sabit tutarak göğüs hizasında sıkıştırın.',
    );
  }
  if (n.contains('incline') &&
      (n.contains('press') || n.contains('bench')) &&
      !n.contains('shoulder')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.inclinePress,
      zone: _MuscleZone.chest,
      equip: equip,
      formTip: 'Kürek kemiklerini sehpaya yaslayıp üst göğüs hizasına itin.',
    );
  }
  if (n.contains('bench press') ||
      n.contains('chest press') ||
      n.contains('squeeze press') ||
      n.contains('svends') ||
      n.contains('landmine chest')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.benchPress,
      zone: _MuscleZone.chest,
      equip: equip,
      formTip: 'Kontrollü şekilde göğüs ortasına indirin ve güçlüce itin.',
    );
  }

  // Triceps
  if (n.contains('skull crusher') ||
      n.contains('lying triceps') ||
      n.contains('tate press')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.skullCrusher,
      zone: _MuscleZone.triceps,
      equip: equip,
      formTip: 'Üst kolları dikeyde sabit tutup yalnızca dirsekten bükün.',
    );
  }
  if (n.contains('pushdown') ||
      n.contains('triceps extension') ||
      n.contains('kickback')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.tricepsPushdown,
      zone: _MuscleZone.triceps,
      equip: equip,
      formTip: 'Dirsekleri gövde yanında kilitleyin, alt noktada arka kolu sıkın.',
    );
  }

  // Biceps
  if (n.contains('curl') && !n.contains('leg curl') && !n.contains('nordic')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.bicepsCurl,
      zone: _MuscleZone.biceps,
      equip: equip,
      formTip: 'Belden ivme almadan dirsekleri sabit tutup kontrollü kaldırın.',
    );
  }

  // Shoulders
  if (n.contains('lateral raise') || n.contains('y-raise')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.lateralRaise,
      zone: _MuscleZone.shoulders,
      equip: equip,
      formTip: 'Dirsekleri hafif bükülü tutup omuz hizasına kadar açın.',
    );
  }
  if (n.contains('front raise') || n.contains('upright row')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.frontRaise,
      zone: _MuscleZone.shoulders,
      equip: equip,
      formTip: 'Gövdeyi sallamadan omuz hizasına kadar kontrollü kaldırın.',
    );
  }
  if (n.contains('overhead press') ||
      n.contains('shoulder press') ||
      n.contains('arnold') ||
      n.contains('push press') ||
      n.contains('pike') ||
      n.contains('handstand') ||
      n.contains('behind-the-neck')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.overheadPress,
      zone: _MuscleZone.shoulders,
      equip: equip,
      formTip: 'Karın kaslarını sıkıp ağırlığı baş hizasının üzerine itin.',
    );
  }

  // Back
  if (n.contains('pull-up') || n.contains('chin-up')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.pullUp,
      zone: n.contains('chin') ? _MuscleZone.biceps : _MuscleZone.back,
      equip: _EquipType.pullupBar,
      formTip: 'Göğsü bara doğru çekin, omuzları kulaklardan uzak tutun.',
    );
  }
  if (n.contains('pulldown')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.latPulldown,
      zone: _MuscleZone.back,
      equip: _EquipType.cable,
      formTip: 'Dirsekleri aşağı çekerek barı üst göğüs hizasına indirin.',
    );
  }
  if (n.contains('seated') && n.contains('row')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.seatedRow,
      zone: _MuscleZone.back,
      equip: equip,
      formTip: 'Sırtı dik tutun ve kürek kemiklerini geride birleştirin.',
    );
  }
  if (n.contains('row') || n.contains('face pull') || n.contains('pull-apart')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.bentOverRow,
      zone: _MuscleZone.back,
      equip: equip,
      formTip: 'Omurgayı nötr tutup dirsekleri kalçaya doğru geriye çekin.',
    );
  }

  // Legs
  if (n.contains('calf')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.calfRaise,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Topukları tam indirip parmak ucunda tepe noktada bekleyin.',
    );
  }
  if (n.contains('hip thrust') || n.contains('glute bridge')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.hipThrust,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Üst noktada kalçayı sıkın, beli aşırı çukurlaştırmayın.',
    );
  }
  if (n.contains('leg extension')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.legExtension,
      zone: _MuscleZone.legs,
      equip: _EquipType.machine,
      formTip: 'Dizleri tam açıp üst noktada ön bacağı 1 saniye sıkın.',
    );
  }
  if (n.contains('leg curl') || n.contains('nordic')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.legCurl,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Kalçayı sehpada sabit tutup topukları kontrollü çekin.',
    );
  }
  if (n.contains('lunge') ||
      n.contains('split squat') ||
      n.contains('step-up')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.lunge,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Gövdeyi dik tutup diz ve kalçayı 90° açıya kontrollü indirin.',
    );
  }
  if (n.contains('deadlift') ||
      n.contains('rack pull') ||
      n.contains('good morning') ||
      n.contains('back extension') ||
      n.contains('swing') ||
      n.contains('pull-through')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.deadlift,
      zone: r.contains('sırt') ? _MuscleZone.back : _MuscleZone.legs,
      equip: equip,
      formTip: 'Sırtı düz tutun, kalçayı geriye itip bacaklardan güç alarak kalkın.',
    );
  }
  if (n.contains('squat') ||
      n.contains('leg press') ||
      n.contains('wall sit') ||
      n.contains('box jump')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.squat,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Dizleri ayak ucu yönünde tutun, kalçayı geriye vererek inin.',
    );
  }

  // Core
  if (n.contains('plank') ||
      n.contains('hollow') ||
      n.contains('bird dog') ||
      n.contains('dead bug') ||
      n.contains('mountain')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.plank,
      zone: _MuscleZone.core,
      equip: _EquipType.bodyweight,
      formTip: 'Karın ve kalçayı sıkarak beli çökertmeden gövdeyi sabit tutun.',
    );
  }
  if (n.contains('leg raise') ||
      n.contains('knee raise') ||
      n.contains('windshield') ||
      n.contains('flutter') ||
      n.contains('scissor') ||
      n.contains('l-sit') ||
      n.contains('dragon flag')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.legRaise,
      zone: _MuscleZone.core,
      equip: equip,
      formTip: 'Bacakları sallamadan karın gücüyle kontrollü kaldırıp indirin.',
    );
  }
  if (n.contains('crunch') ||
      n.contains('sit-up') ||
      n.contains('twist') ||
      n.contains('v-up') ||
      n.contains('heel') ||
      n.contains('woodchopper') ||
      n.contains('pallof') ||
      n.contains('rollout') ||
      n.contains('side bend')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.crunch,
      zone: _MuscleZone.core,
      equip: equip,
      formTip: 'Boynu zorlamadan göğsü kalçaya doğru karın kasıyla bükün.',
    );
  }

  // Fallback by region
  if (r.contains('göğüs')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.benchPress,
      zone: _MuscleZone.chest,
      equip: equip,
      formTip: 'Kontrollü indirin, hedef kası hissederek itin.',
    );
  }
  if (r.contains('sırt')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.bentOverRow,
      zone: _MuscleZone.back,
      equip: equip,
      formTip: 'Omurgayı düz tutarak kürek kemiklerini sıkıştırın.',
    );
  }
  if (r.contains('omuz')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.overheadPress,
      zone: _MuscleZone.shoulders,
      equip: equip,
      formTip: 'Kontrollü tempoda baş hizasının üzerine itin.',
    );
  }
  if (r.contains('biceps') || r.contains('ön kol')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.bicepsCurl,
      zone: _MuscleZone.biceps,
      equip: equip,
      formTip: 'Dirsekleri sabit tutarak ağırlığı kontrollü kaldırın.',
    );
  }
  if (r.contains('triceps') || r.contains('arka kol')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.tricepsPushdown,
      zone: _MuscleZone.triceps,
      equip: equip,
      formTip: 'Dirsekleri sabit tutup arka kolu tam kasın.',
    );
  }
  if (r.contains('bacak')) {
    return ExerciseMotionSpec(
      motion: ExerciseMotionType.squat,
      zone: _MuscleZone.legs,
      equip: equip,
      formTip: 'Dengeli ve kontrollü bir iniş-çıkış temposu koruyun.',
    );
  }
  return ExerciseMotionSpec(
    motion: ExerciseMotionType.crunch,
    zone: _MuscleZone.core,
    equip: equip,
    formTip: 'Nefes kontrolü ile merkez bölgeyi sıkı tutun.',
  );
}

const String _kMediaBaseUrl =
    'https://raw.githubusercontent.com/mehderturker/fit_rex/develop/media/exercises';

const Map<ExerciseMotionType, String> kCustomMotionMediaSlugs = {
  ExerciseMotionType.benchPress: 'barbell_bench_press',
  ExerciseMotionType.inclinePress: 'incline_press',
  ExerciseMotionType.chestFly: 'chest_fly',
  ExerciseMotionType.pushUp: 'push_up',
  ExerciseMotionType.dips: 'dips',
  ExerciseMotionType.tricepsPushdown: 'triceps_pushdown',
  ExerciseMotionType.skullCrusher: 'skull_crusher',
  ExerciseMotionType.bicepsCurl: 'biceps_curl',
  ExerciseMotionType.bentOverRow: 'bent_over_row',
  ExerciseMotionType.latPulldown: 'lat_pulldown',
  ExerciseMotionType.pullUp: 'pull_up',
  ExerciseMotionType.seatedRow: 'seated_row',
  ExerciseMotionType.overheadPress: 'overhead_press',
  ExerciseMotionType.lateralRaise: 'lateral_raise',
  ExerciseMotionType.frontRaise: 'front_raise',
  ExerciseMotionType.squat: 'squat',
  ExerciseMotionType.deadlift: 'deadlift',
  ExerciseMotionType.lunge: 'lunge',
  ExerciseMotionType.hipThrust: 'hip_thrust',
  ExerciseMotionType.legExtension: 'leg_extension',
  ExerciseMotionType.legCurl: 'leg_curl',
  ExerciseMotionType.calfRaise: 'calf_raise',
  ExerciseMotionType.plank: 'plank',
  ExerciseMotionType.crunch: 'crunch',
  ExerciseMotionType.legRaise: 'leg_raise',
};

const Map<String, String> kCustomExerciseMediaSlugs = {
  // Chest
  'barbell bench press': 'barbell_bench_press',
  'smith machine flat bench press': 'smith_machine_flat_bench_press',
  'flat dumbbell press': 'dumbbell_bench_press',
  'dumbbell bench press': 'dumbbell_bench_press',
  'chest press machine': 'machine_chest_press',
  'machine chest press': 'machine_chest_press',
  'incline machine chest press': 'machine_chest_press',
  'decline machine chest press': 'machine_chest_press',
  'plate-loaded iso-lateral chest press': 'plate_loaded_iso_lateral_chest_press',
  'plate-loaded iso-lateral incline press': 'plate_loaded_iso_lateral_incline_press',
  'incline dumbbell press': 'incline_dumbbell_press',
  'incline barbell bench press': 'incline_barbell_bench_press',
  'smith machine incline bench press': 'incline_barbell_bench_press',
  'landmine chest press': 'landmine_chest_press',
  'decline barbell bench press': 'decline_bench_press',
  'decline dumbbell bench press': 'decline_dumbbell_bench_press',
  'smith machine decline bench press': 'decline_bench_press',
  'dumbbell fly': 'chest_fly',
  'dumbbell squeeze press (hex press)': 'dumbbell_squeeze_press',
  'incline dumbbell flyes': 'chest_fly',
  'decline dumbbell flyes': 'chest_fly',
  'pec deck fly': 'pec_deck_fly',
  'cable crossover': 'cable_crossover',
  'seated cable chest press': 'seated_cable_chest_press',
  'standing cable chest press': 'standing_cable_chest_press',
  'high-to-low cable crossover': 'cable_crossover',
  'low-to-high cable fly': 'cable_crossover',
  'incline cable fly': 'cable_crossover',
  'push-up': 'push_up',
  'resistance band chest press': 'resistance_band_chest_press',
  'resistance band fly': 'resistance_band_fly',
  'diamond push-up': 'diamond_push_up',
  'chest dips': 'dips',
  'ring dips': 'ring_dips',
  'weighted chest dips': 'dips',
  'triceps dips': 'dips',
  'weighted triceps dips': 'dips',
  // Legs
  'barbell back squat': 'squat',
  'bodyweight squat': 'bodyweight_squat',
  'resistance band squat': 'resistance_band_squat',
  'resistance band lateral walk': 'resistance_band_lateral_walk',
  'landmine squat': 'landmine_squat',
  'jump squat': 'jump_squat',
  'wall sit': 'wall_sit',
  'barbell box squat': 'barbell_box_squat',
  'front squat': 'front_squat',
  'smith machine squat': 'smith_squat',
  'hack squat': 'hack_squat',
  'pendulum squat': 'pendulum_squat',
  'belt squat': 'belt_squat',
  'box jump': 'box_jump',
  'leg press': 'leg_press',
  'single-leg press': 'single_leg_press',
  'dumbbell goblet squat': 'goblet_squat',
  'goblet squat': 'goblet_squat',
  'deadlift': 'deadlift',
  'dumbbell deadlift': 'dumbbell_deadlift',
  'sumo deadlift': 'sumo_deadlift',
  'rack pull': 'rack_pull',
  'romanian deadlift (rdl)': 'romanian_deadlift',
  'dumbbell romanian deadlift': 'dumbbell_romanian_deadlift',
  'single-leg dumbbell romanian deadlift': 'single_leg_dumbbell_romanian_deadlift',
  'smith machine romanian deadlift': 'smith_machine_romanian_deadlift',
  'romanian deadlift': 'romanian_deadlift',
  'stiff-legged deadlift': 'romanian_deadlift',
  'barbell good morning': 'barbell_good_morning',
  'walking dumbbell lunge': 'lunge',
  'dumbbell step-up': 'dumbbell_step_up',
  'glute kickback machine': 'glute_kickback_machine',
  'dumbbell reverse lunge': 'dumbbell_reverse_lunge',
  'bulgarian split squat': 'bulgarian_split_squat',
  'pistol squat': 'pistol_squat',
  'sissy squat': 'sissy_squat',
  'dumbbell side lunge': 'dumbbell_side_lunge',
  'leg extension': 'leg_extension',
  'single-leg extension': 'single_leg_extension',
  'seated leg curl': 'leg_curl',
  'lying leg curl': 'lying_leg_curl',
  'standing single-leg curl': 'standing_single_leg_curl',
  'resistance band leg curl': 'resistance_band_leg_curl',
  'nordic hamstring curl': 'nordic_hamstring_curl',
  'cable pull-through': 'cable_pull_through',
  'standing calf raise': 'calf_raise',
  'bodyweight calf raise': 'bodyweight_calf_raise',
  'single-leg dumbbell calf raise': 'single_leg_dumbbell_calf_raise',
  'smith machine calf raise': 'smith_machine_calf_raise',
  'seated calf raise machine': 'seated_calf_raise',
  'donkey calf raise machine': 'donkey_calf_raise',
  'hip thrust': 'hip_thrust',
  'glute bridge': 'glute_bridge',
  'single-leg glute bridge': 'single_leg_glute_bridge',
  'resistance band glute bridge': 'resistance_band_glute_bridge',
  'resistance band kickback': 'resistance_band_kickback',
  'smith machine hip thrust': 'smith_machine_hip_thrust',
  'barbell glute bridge': 'barbell_glute_bridge',
  'hip abduction machine': 'hip_abduction',
  'hip adduction machine': 'hip_adduction',
  'kettlebell swing': 'kettlebell_swing',
  // Back
  'barbell bent-over row': 'bent_over_row',
  'pendlay row': 'bent_over_row',
  'inverted row': 'inverted_row',
  'landmine row': 'landmine_row',
  'dumbbell bent-over row': 'dumbbell_bent_over_row',
  'chest-supported dumbbell row': 'dumbbell_bent_over_row',
  'dumbbell row': 'dumbbell_bent_over_row',
  'lat pulldown': 'lat_pulldown',
  'resistance band lat pulldown': 'resistance_band_lat_pulldown',
  'resistance band row': 'resistance_band_row',
  'close-grip lat pulldown': 'lat_pulldown',
  'straight-arm pulldown': 'straight_arm_pulldown',
  'dumbbell pullover': 'dumbbell_pullover',
  'pull-up': 'pull_up',
  'assisted pull-up': 'assisted_pull_up',
  'weighted pull-up': 'pull_up',
  'chin-up': 'chin_up',
  'weighted chin-up': 'chin_up',
  'back extension (hyperextension)': 'back_extension',
  'weighted back extension': 'back_extension',
  'superman': 'superman',
  'seated cable row': 'seated_row',
  'machine row': 'machine_row',
  'plate-loaded iso-lateral row': 'plate_loaded_iso_lateral_row',
  't-bar row': 't_bar_row',
  'chest-supported t-bar row': 'chest_supported_t_bar_row',
  'barbell shrug': 'barbell_shrug',
  'dumbbell shrugs': 'dumbbell_shrugs',
  'cable shrug': 'cable_shrug',
  // Shoulders
  'overhead barbell press (ohp)': 'overhead_press',
  'pike push-up': 'pike_push_up',
  'handstand push-up': 'handstand_push_up',
  'push press': 'overhead_press',
  'seated dumbbell shoulder press': 'dumbbell_shoulder_press',
  'dumbbell shoulder press': 'dumbbell_shoulder_press',
  'machine shoulder press': 'machine_shoulder_press',
  'plate-loaded iso-lateral shoulder press': 'plate_loaded_iso_lateral_shoulder_press',
  'landmine shoulder press': 'landmine_shoulder_press',
  'smith machine shoulder press': 'smith_machine_shoulder_press',
  'arnold press': 'arnold_press',
  'dumbbell lateral raise': 'lateral_raise',
  'cable lateral raise': 'cable_lateral_raise',
  'resistance band lateral raise': 'resistance_band_lateral_raise',
  'resistance band shoulder press': 'resistance_band_shoulder_press',
  'machine lateral raise': 'machine_lateral_raise',
  'barbell upright row': 'barbell_upright_row',
  'cable upright row': 'cable_upright_row',
  'dumbbell front raise': 'front_raise',
  'barbell front raise': 'barbell_front_raise',
  'cable front raise': 'cable_front_raise',
  'face pull': 'face_pull',
  'reverse pec deck fly': 'reverse_pec_deck_fly',
  'bent-over dumbbell reverse fly': 'bent_over_dumbbell_reverse_fly',
  'chest-supported dumbbell reverse fly': 'chest_supported_dumbbell_reverse_fly',
  'cable reverse fly': 'cable_reverse_fly',
  'resistance band pull-apart': 'resistance_band_pull_apart',
  // Arms
  'dumbbell biceps curl': 'biceps_curl',
  'resistance band biceps curl': 'resistance_band_biceps_curl',
  'incline dumbbell curl': 'incline_dumbbell_curl',
  'machine biceps curl': 'machine_biceps_curl',
  'ez-bar curl': 'ez_bar_curl',
  'barbell biceps curl': 'barbell_biceps_curl',
  'barbell curl': 'barbell_biceps_curl',
  'cable biceps curl': 'cable_biceps_curl',
  'high cable curl': 'high_cable_curl',
  'bayesian cable curl': 'bayesian_cable_curl',
  'barbell drag curl': 'barbell_drag_curl',
  'cable drag curl': 'cable_drag_curl',
  'dumbbell drag curl': 'dumbbell_drag_curl',
  'hammer curl': 'hammer_curl',
  'resistance band hammer curl': 'resistance_band_hammer_curl',
  'cable rope hammer curl': 'cable_rope_hammer_curl',
  'cross-body hammer curl': 'hammer_curl',
  'preacher curl': 'preacher_curl',
  'dumbbell preacher curl': 'dumbbell_preacher_curl',
  'preacher barbell curl': 'preacher_barbell_curl',
  'preacher cable curl': 'preacher_cable_curl',
  'machine preacher curl': 'machine_preacher_curl',
  'preacher ez-bar curl': 'preacher_curl',
  'spider curl': 'spider_curl',
  'concentration curl': 'concentration_curl',
  'zottman curl': 'zottman_curl',
  'cable triceps pushdown': 'triceps_pushdown',
  'resistance band triceps pushdown': 'resistance_band_triceps_pushdown',
  'resistance band overhead extension': 'resistance_band_overhead_extension',
  'cable rope triceps pushdown': 'triceps_pushdown',
  'v-bar triceps pushdown': 'triceps_pushdown',
  'reverse-grip cable pushdown': 'reverse_grip_cable_pushdown',
  'ez-bar skull crusher': 'skull_crusher',
  'barbell lying triceps extension (skull crusher)': 'barbell_lying_triceps_extension',
  'bodyweight triceps extension': 'bodyweight_triceps_extension',
  'dumbbell lying triceps extension': 'dumbbell_lying_triceps_extension',
  'tate press': 'tate_press',
  'seated triceps dip machine': 'seated_triceps_dip_machine',
  'assisted triceps dip machine': 'assisted_triceps_dip_machine',
  'incline ez-bar skull crusher': 'skull_crusher',
  'overhead dumbbell extension': 'overhead_dumbbell_extension',
  'seated dumbbell overhead triceps extension': 'overhead_dumbbell_extension',
  'cable rope overhead triceps extension': 'cable_rope_overhead_triceps_extension',
  'overhead cable extension': 'cable_rope_overhead_triceps_extension',
  'close-grip bench press': 'close_grip_bench_press',
  'smith machine close-grip bench press': 'close_grip_bench_press',
  'bench dips': 'bench_dips',
  'cable kickback': 'cable_kickback',
  'dumbbell kickback': 'dumbbell_kickback',
  'machine triceps extension': 'machine_triceps_extension',
  // Core
  'plank': 'plank',
  'weighted plank': 'plank',
  'side plank': 'side_plank',
  'side plank hip dip': 'side_plank_hip_dip',
  'crunch': 'crunch',
  'resistance band crunch': 'resistance_band_crunch',
  'resistance band woodchopper': 'resistance_band_woodchopper',
  'weighted crunch': 'crunch',
  'ab crunch machine': 'ab_crunch_machine',
  'cable crunch': 'cable_crunch',
  'reverse crunch': 'reverse_crunch',
  'decline sit-up': 'decline_sit_up',
  'weighted decline sit-up': 'decline_sit_up',
  'hollow body hold': 'hollow_body_hold',
  'bird dog': 'bird_dog',
  'cable woodchopper (high-to-low)': 'cable_woodchopper',
  'cable woodchopper (low-to-high)': 'cable_woodchopper_low_to_high',
  'cable pallof press': 'cable_pallof_press',
  'dead bug': 'dead_bug',
  'bicycle crunch': 'bicycle_crunch',
  'russian twist': 'russian_twist',
  'landmine twist': 'landmine_twist',
  'ab wheel rollout': 'ab_wheel_rollout',
  'standing ab wheel rollout': 'standing_ab_wheel_rollout',
  'hanging leg raise': 'leg_raise',
  'leg raise': 'leg_raise_floor',
  'hanging knee raise': 'hanging_knee_raise',
  "captain's chair leg raise": 'captains_chair_leg_raise',
  'dragon flag': 'dragon_flag',
  'flutter kicks': 'flutter_kicks',
  'hanging windshield wiper': 'hanging_windshield_wiper',
  'heel touches': 'heel_touches',
  'l-sit hold': 'l_sit_hold',
  'plank shoulder tap': 'plank_shoulder_tap',
  'stability ball pike': 'stability_ball_pike',
  "farmer's walk": 'farmers_walk',
  'mountain climber': 'mountain_climber',
  'v-up': 'v_up',
};

const Map<String, int> kMultiFrameExerciseCounts = {
  'farmers_walk': 4,
};

bool hasExactExerciseAnimation(String exerciseName) =>
    kCustomExerciseMediaSlugs.containsKey(exerciseName.trim().toLowerCase());

String? resolveCustomMediaSlug(String exerciseName, ExerciseMotionType motion) {
  return kCustomExerciseMediaSlugs[exerciseName.trim().toLowerCase()];
}

class ExerciseAnimationView extends StatefulWidget {
  final String exerciseName;
  final String region;
  final double height;
  final bool showCaption;

  const ExerciseAnimationView({
    super.key,
    required this.exerciseName,
    required this.region,
    this.height = 148,
    this.showCaption = true,
  });

  @override
  State<ExerciseAnimationView> createState() => _ExerciseAnimationViewState();
}

class _ExerciseAnimationViewState extends State<ExerciseAnimationView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _buildVisual(ExerciseMotionSpec spec) {
    final slug = resolveCustomMediaSlug(widget.exerciseName, spec.motion);
    final vectorFallback = AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        return CustomPaint(
          painter: _ExerciseVectorPainter(spec: spec, t: t),
        );
      },
    );

    if (slug == null) return vectorFallback;

    final multiCount = kMultiFrameExerciseCounts[slug];
    if (multiCount != null && multiCount >= 3) {
      return _MultiFrameNetworkPlayer(
        frameUrls: List.generate(
          multiCount,
          (i) => '$_kMediaBaseUrl/${slug}_${i + 1}.webp',
        ),
        fallback: vectorFallback,
      );
    }

    return _TwoFrameNetworkPlayer(
      startUrl: '$_kMediaBaseUrl/${slug}_start.webp',
      peakUrl: '$_kMediaBaseUrl/${slug}_peak.webp',
      controller: _ctrl,
      fallback: vectorFallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = classifyExerciseMotion(widget.exerciseName, widget.region);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: FitRexColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FitRexColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: widget.height,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: widget.showCaption
                  ? const BorderRadius.vertical(top: Radius.circular(13))
                  : BorderRadius.circular(13),
              child: _buildVisual(spec),
            ),
          ),
          if (widget.showCaption)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: const BoxDecoration(
                color: FitRexColors.cardAlt,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(13)),
                border: Border(top: BorderSide(color: FitRexColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      _ActivationLegendChip(
                        color: const Color(0xFFEF4444),
                        label: 'Ana: ${spec.activation.primary.join(', ')}',
                      ),
                      if (spec.activation.secondary.isNotEmpty)
                        _ActivationLegendChip(
                          color: const Color(0xFFF59E0B),
                          label:
                              'Yardımcı: ${spec.activation.secondary.join(', ')}',
                        ),
                      if (spec.activation.stabilizer.isNotEmpty)
                        _ActivationLegendChip(
                          color: const Color(0xFFFACC15).withValues(alpha: 0.7),
                          label:
                              'Minimal: ${spec.activation.stabilizer.join(', ')}',
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    spec.formTip,
                    style: const TextStyle(
                      color: FitRexColors.muted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

void showExerciseDemoSheet(
  BuildContext context, {
  required String name,
  required String region,
  String? meta,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: FitRexColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        region.toUpperCase(),
                        style: const TextStyle(
                          color: FitRexColors.gold,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      if (meta != null && meta.isNotEmpty)
                        Text(
                          meta,
                          style: const TextStyle(
                              color: FitRexColors.muted, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon:
                      const Icon(Icons.close_rounded, color: FitRexColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ExerciseAnimationView(
              exerciseName: name,
              region: region,
              height: 200,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pose {
  final Offset head;
  final Offset shoulder;
  final Offset elbow;
  final Offset hand;
  final Offset hip;
  final Offset knee;
  final Offset ankle;
  final Offset? farKnee;
  final Offset? farAnkle;

  const _Pose({
    required this.head,
    required this.shoulder,
    required this.elbow,
    required this.hand,
    required this.hip,
    required this.knee,
    required this.ankle,
    this.farKnee,
    this.farAnkle,
  });

  static _Pose lerp(_Pose a, _Pose b, double t) => _Pose(
        head: Offset.lerp(a.head, b.head, t)!,
        shoulder: Offset.lerp(a.shoulder, b.shoulder, t)!,
        elbow: Offset.lerp(a.elbow, b.elbow, t)!,
        hand: Offset.lerp(a.hand, b.hand, t)!,
        hip: Offset.lerp(a.hip, b.hip, t)!,
        knee: Offset.lerp(a.knee, b.knee, t)!,
        ankle: Offset.lerp(a.ankle, b.ankle, t)!,
        farKnee: a.farKnee != null && b.farKnee != null
            ? Offset.lerp(a.farKnee, b.farKnee, t)
            : null,
        farAnkle: a.farAnkle != null && b.farAnkle != null
            ? Offset.lerp(a.farAnkle, b.farAnkle, t)
            : null,
      );
}

class _ExerciseVectorPainter extends CustomPainter {
  final ExerciseMotionSpec spec;
  final double t;

  const _ExerciseVectorPainter({required this.spec, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(Offset norm) => Offset(norm.dx * size.width, norm.dy * size.height);

    // Subtle floor grid / ground line
    final floorPaint = Paint()
      ..color = FitRexColors.border
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width * 0.12, size.height * 0.86),
      Offset(size.width * 0.88, size.height * 0.86),
      floorPaint,
    );

    final (start, end) = _posesFor(spec.motion);
    final pose = _Pose.lerp(start, end, t);

    // Draw bench / pull-up bar / cable tower behind athlete
    _drawProp(canvas, size, pose, p);

    final thighTier = spec.activation.tierFor(_BodySegment.thigh);
    final calfTier = spec.activation.tierFor(_BodySegment.calf);
    final upperTorsoTier = spec.activation.tierFor(_BodySegment.upperTorso);
    final lowerTorsoTier = spec.activation.tierFor(_BodySegment.lowerTorso);
    final upperArmTier = spec.activation.tierFor(_BodySegment.upperArm);
    final forearmTier = spec.activation.tierFor(_BodySegment.forearm);
    final shoulderTier = spec.activation.tierFor(_BodySegment.shoulderCap);

    // 3/4 perspective far-side depth offset
    final farLegOffset = const Offset(-14, -5);
    final farArmOffset = const Offset(-15, -6);

    final farHipPx = p(pose.hip) + farLegOffset * 0.45;
    final farKneePx = pose.farKnee != null
        ? p(pose.farKnee!)
        : p(pose.knee) + farLegOffset;
    final farAnklePx = pose.farAnkle != null
        ? p(pose.farAnkle!)
        : p(pose.ankle) + farLegOffset;

    final shoulderPx = p(pose.shoulder);
    final hipPx = p(pose.hip);
    final midTorsoPx = Offset.lerp(shoulderPx, hipPx, 0.54)!;
    final headPx = p(pose.head);

    final farShoulderPx = shoulderPx + farArmOffset * 0.55;
    final farElbowPx = p(pose.elbow) + farArmOffset;
    final farHandPx = p(pose.hand) + farArmOffset;

    // 1. Far Arm & Far Leg (behind torso for 3/4 depth)
    _drawMuscleBelly(
      canvas,
      farHipPx,
      farKneePx,
      startRadius: 9.0,
      midRadius: 10.5,
      endRadius: 5.8,
      tier: thighTier,
      muted: true,
    );
    _drawMuscleBelly(
      canvas,
      farKneePx,
      farAnklePx,
      startRadius: 5.8,
      midRadius: 7.4,
      endRadius: 3.8,
      tier: calfTier,
      muted: true,
    );
    _drawMuscleBelly(
      canvas,
      farShoulderPx,
      farElbowPx,
      startRadius: 6.5,
      midRadius: 7.8,
      endRadius: 5.0,
      tier: upperArmTier,
      muted: true,
    );
    _drawMuscleBelly(
      canvas,
      farElbowPx,
      farHandPx,
      startRadius: 5.0,
      midRadius: 5.6,
      endRadius: 3.4,
      tier: forearmTier,
      muted: true,
    );

    // 2. Near Leg (Thigh & Calf + Foot)
    _drawMuscleBelly(
      canvas,
      hipPx,
      p(pose.knee),
      startRadius: 10.0,
      midRadius: 12.0,
      endRadius: 6.4,
      tier: thighTier,
    );
    _drawMuscleBelly(
      canvas,
      p(pose.knee),
      p(pose.ankle),
      startRadius: 6.2,
      midRadius: 8.2,
      endRadius: 4.0,
      tier: calfTier,
    );
    final anklePx = p(pose.ankle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(anklePx.dx - 4, anklePx.dy - 2, 16, 6),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF94A3B8),
    );

    // 3. Sculpted Torso (Core Abs + Chest/Back)
    _drawMuscleBelly(
      canvas,
      midTorsoPx,
      hipPx,
      startRadius: 10.8,
      midRadius: 10.2,
      endRadius: 9.6,
      tier: lowerTorsoTier,
      isCoreAbs: true,
    );
    _drawMuscleBelly(
      canvas,
      shoulderPx,
      midTorsoPx,
      startRadius: 13.8,
      midRadius: 14.2,
      endRadius: 10.8,
      tier: upperTorsoTier,
    );

    // 4. Neck + Anatomical Head
    _drawMuscleBelly(
      canvas,
      shoulderPx,
      headPx,
      startRadius: 5.2,
      midRadius: 4.6,
      endRadius: 4.4,
      tier: MuscleTier.none,
    );
    final headR = size.height * 0.068;
    canvas.drawCircle(
      headPx,
      headR,
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawCircle(
      headPx,
      headR,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke,
    );

    // 5. Near Arm (Upper Arm & Forearm + Deltoid Cap)
    _drawMuscleBelly(
      canvas,
      shoulderPx,
      p(pose.elbow),
      startRadius: 7.4,
      midRadius: 8.8,
      endRadius: 5.4,
      tier: upperArmTier,
    );
    _drawMuscleBelly(
      canvas,
      p(pose.elbow),
      p(pose.hand),
      startRadius: 5.4,
      midRadius: 6.4,
      endRadius: 3.6,
      tier: forearmTier,
    );
    _drawDeltoidCap(canvas, shoulderPx, p(pose.elbow), shoulderTier);

    // Equipment badge in top-left corner
    final textPainter = TextPainter(
      text: TextSpan(
        text: spec.equipLabel,
        style: const TextStyle(
          color: FitRexColors.gold,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, 8, textPainter.width + 12, 18),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      badgeRect,
      Paint()..color = FitRexColors.gold.withValues(alpha: 0.14),
    );
    textPainter.paint(canvas, const Offset(16, 10.5));

    // Joints (clear rimmed circles so elbow & shoulder angles stand out)
    final jointRim = Paint()..color = const Color(0xFFF3F4F6);
    final jointCore = Paint()..color = FitRexColors.surface;
    for (final j in [pose.shoulder, pose.elbow, pose.hip, pose.knee]) {
      canvas.drawCircle(p(j), 4.5, jointRim);
      canvas.drawCircle(p(j), 2.2, jointCore);
    }

    // Equipment at hand
    _drawEquipmentAtHand(canvas, size, pose, p);
  }

  Color _fillForTier(MuscleTier tier, {bool muted = false}) {
    if (muted) {
      switch (tier) {
        case MuscleTier.primary:
          return const Color(0xFFB91C1C);
        case MuscleTier.secondary:
          return const Color(0xFFC2410C);
        case MuscleTier.stabilizer:
          return const Color(0xFFA16207).withValues(alpha: 0.72);
        case MuscleTier.none:
          return const Color(0xFF94A3B8);
      }
    }
    switch (tier) {
      case MuscleTier.primary:
        return const Color(0xFFEF4444);
      case MuscleTier.secondary:
        return const Color(0xFFF59E0B);
      case MuscleTier.stabilizer:
        return const Color(0xFFFACC15).withValues(alpha: 0.85);
      case MuscleTier.none:
        return const Color(0xFFCBD5E1);
    }
  }

  Color _rimForTier(MuscleTier tier, {bool muted = false}) {
    return muted ? const Color(0xFF1E293B) : const Color(0xFF0F172A);
  }

  void _drawMuscleBelly(
    Canvas canvas,
    Offset a,
    Offset b, {
    required double startRadius,
    required double midRadius,
    required double endRadius,
    required MuscleTier tier,
    bool muted = false,
    bool isCoreAbs = false,
  }) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1.0) return;
    final nx = -dy / len;
    final ny = dx / len;
    final n = Offset(nx, ny);

    final mid = Offset.lerp(a, b, 0.45)!;
    final aL = a + n * startRadius;
    final aR = a - n * startRadius;
    final mL = mid + n * midRadius;
    final mR = mid - n * midRadius;
    final bL = b + n * endRadius;
    final bR = b - n * endRadius;

    final path = Path()
      ..moveTo(aL.dx, aL.dy)
      ..quadraticBezierTo(mL.dx, mL.dy, bL.dx, bL.dy)
      ..lineTo(bR.dx, bR.dy)
      ..quadraticBezierTo(mR.dx, mR.dy, aR.dx, aR.dy)
      ..close();

    canvas.drawPath(path, Paint()..color = _fillForTier(tier, muted: muted));
    canvas.drawPath(
      path,
      Paint()
        ..color = _rimForTier(tier, muted: muted)
        ..strokeWidth = 1.25
        ..style = PaintingStyle.stroke,
    );

    if (!muted) {
      final fiberPaint = Paint()
        ..color = tier == MuscleTier.none
            ? const Color(0xFF0F172A).withValues(alpha: 0.25)
            : Colors.black.withValues(alpha: 0.28)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      if (isCoreAbs) {
        for (final frac in [0.30, 0.56, 0.80]) {
          final c = Offset.lerp(a, b, frac)!;
          canvas.drawLine(c - n * 6.5, c + n * 6.5, fiberPaint);
        }
        canvas.drawLine(
          Offset.lerp(a, b, 0.14)!,
          Offset.lerp(a, b, 0.88)!,
          fiberPaint,
        );
      } else {
        for (final side in [-0.42, 0.0, 0.42]) {
          final sPt = Offset.lerp(a, b, 0.15)! + n * (startRadius * side);
          final cPt = mid + n * (midRadius * side * 1.12);
          final ePt = Offset.lerp(a, b, 0.85)! + n * (endRadius * side);
          final fPath = Path()
            ..moveTo(sPt.dx, sPt.dy)
            ..quadraticBezierTo(cPt.dx, cPt.dy, ePt.dx, ePt.dy);
          canvas.drawPath(fPath, fiberPaint);
        }
      }
    }
  }

  void _drawDeltoidCap(
    Canvas canvas,
    Offset shoulder,
    Offset elbow,
    MuscleTier tier,
  ) {
    final dir = elbow - shoulder;
    final len = dir.distance;
    if (len < 1.0) return;
    final unit = dir / len;
    final endPt = shoulder + unit * math.min(len * 0.34, 15.0);
    _drawMuscleBelly(
      canvas,
      shoulder - unit * 3.0,
      endPt,
      startRadius: 8.5,
      midRadius: 9.8,
      endRadius: 5.5,
      tier: tier,
    );
  }

  void _drawProp(
    Canvas canvas,
    Size size,
    _Pose pose,
    Offset Function(Offset) p,
  ) {
    final benchPaint = Paint()
      ..color = const Color(0xFF374151)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    switch (spec.motion) {
      case ExerciseMotionType.benchPress:
      case ExerciseMotionType.chestFly:
      case ExerciseMotionType.skullCrusher:
        canvas.drawLine(p(const Offset(0.28, 0.66)), p(const Offset(0.68, 0.66)), benchPaint);
        canvas.drawLine(p(const Offset(0.36, 0.66)), p(const Offset(0.36, 0.86)), benchPaint);
        canvas.drawLine(p(const Offset(0.60, 0.66)), p(const Offset(0.60, 0.86)), benchPaint);
      case ExerciseMotionType.inclinePress:
        canvas.drawLine(p(const Offset(0.34, 0.44)), p(const Offset(0.56, 0.68)), benchPaint);
        canvas.drawLine(p(const Offset(0.56, 0.68)), p(const Offset(0.68, 0.68)), benchPaint);
        canvas.drawLine(p(const Offset(0.42, 0.56)), p(const Offset(0.42, 0.86)), benchPaint);
        canvas.drawLine(p(const Offset(0.62, 0.68)), p(const Offset(0.62, 0.86)), benchPaint);
      case ExerciseMotionType.pullUp:
      case ExerciseMotionType.legRaise:
        canvas.drawLine(p(const Offset(0.34, 0.14)), p(const Offset(0.66, 0.14)), benchPaint);
      case ExerciseMotionType.latPulldown:
      case ExerciseMotionType.seatedRow:
      case ExerciseMotionType.tricepsPushdown:
        // Seat or cable line
        if (spec.motion == ExerciseMotionType.latPulldown ||
            spec.motion == ExerciseMotionType.seatedRow) {
          canvas.drawLine(p(const Offset(0.42, 0.66)), p(const Offset(0.58, 0.66)), benchPaint);
          canvas.drawLine(p(const Offset(0.50, 0.66)), p(const Offset(0.50, 0.86)), benchPaint);
        }
        final cableAnchor = spec.motion == ExerciseMotionType.seatedRow
            ? const Offset(0.76, 0.56)
            : const Offset(0.54, 0.12);
        canvas.drawLine(
          p(cableAnchor),
          p(pose.hand),
          Paint()
            ..color = FitRexColors.gold.withValues(alpha: 0.7)
            ..strokeWidth = 2,
        );
      case ExerciseMotionType.legExtension:
      case ExerciseMotionType.legCurl:
      case ExerciseMotionType.dips:
        canvas.drawLine(p(const Offset(0.38, 0.64)), p(const Offset(0.58, 0.64)), benchPaint);
        canvas.drawLine(p(const Offset(0.48, 0.64)), p(const Offset(0.48, 0.86)), benchPaint);
      case ExerciseMotionType.hipThrust:
        canvas.drawLine(p(const Offset(0.24, 0.64)), p(const Offset(0.42, 0.64)), benchPaint);
        canvas.drawLine(p(const Offset(0.33, 0.64)), p(const Offset(0.33, 0.86)), benchPaint);
      default:
        break;
    }
  }

  void _drawEquipmentAtHand(
    Canvas canvas,
    Size size,
    _Pose pose,
    Offset Function(Offset) p,
  ) {
    if (spec.equip == _EquipType.bodyweight ||
        spec.equip == _EquipType.pullupBar) {
      return;
    }
    final handPx = p(pose.hand);
    final platePaint = Paint()..color = FitRexColors.gold;
    final darkHubPaint = Paint()..color = FitRexColors.surface;
    final plateRimPaint = Paint()
      ..color = const Color(0xFFFDE68A)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    final barPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    if (spec.equip == _EquipType.barbell) {
      // Connected barbell shaft across both hands with Olympic plates on both ends
      final farHandPx = handPx + const Offset(-15, -6);
      final dir = handPx - farHandPx;
      final unit = dir.distance > 0.1 ? dir / dir.distance : const Offset(1, 0);
      final leftPlateCenter = farHandPx - unit * 16;
      final rightPlateCenter = handPx + unit * 16;

      canvas.drawLine(
        leftPlateCenter - unit * 7,
        rightPlateCenter + unit * 7,
        barPaint,
      );
      for (final c in [leftPlateCenter, rightPlateCenter]) {
        canvas.drawCircle(c, 12.0, platePaint);
        canvas.drawCircle(c, 12.0, plateRimPaint);
        canvas.drawCircle(c, 4.0, darkHubPaint);
      }
    } else if (spec.equip == _EquipType.dumbbell) {
      // Classic two-sided dumbbells in BOTH hands
      for (final hp in [handPx + const Offset(-15, -6), handPx]) {
        canvas.drawLine(
          hp + const Offset(-8, 0),
          hp + const Offset(8, 0),
          barPaint,
        );
        for (final dx in [-8.0, 8.0]) {
          final rect = Rect.fromCenter(
            center: hp + Offset(dx, 0),
            width: 5.0,
            height: 13,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            platePaint,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            plateRimPaint,
          );
        }
      }
    } else if (spec.equip == _EquipType.cable) {
      // Cable D-handle
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: handPx, width: 10, height: 10),
          const Radius.circular(3),
        ),
        plateRimPaint,
      );
      canvas.drawCircle(handPx, 3.0, platePaint);
    } else {
      // Machine roller / grip pad
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: handPx, width: 14, height: 8),
          const Radius.circular(4),
        ),
        platePaint,
      );
    }
  }

  (_Pose, _Pose) _posesFor(ExerciseMotionType motion) {
    switch (motion) {
      case ExerciseMotionType.benchPress:
        return (
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.41, 0.43),
            hand: Offset(0.40, 0.27),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.33, 0.72),
            hand: Offset(0.40, 0.50),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
        );
      case ExerciseMotionType.chestFly:
        return (
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.42, 0.43),
            hand: Offset(0.41, 0.27),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.31, 0.66),
            hand: Offset(0.24, 0.58),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
        );
      case ExerciseMotionType.inclinePress:
        return (
          const _Pose(
            head: Offset(0.35, 0.36),
            shoulder: Offset(0.41, 0.44),
            elbow: Offset(0.44, 0.30),
            hand: Offset(0.46, 0.16),
            hip: Offset(0.55, 0.63),
            knee: Offset(0.66, 0.66),
            ankle: Offset(0.67, 0.85),
          ),
          const _Pose(
            head: Offset(0.35, 0.36),
            shoulder: Offset(0.41, 0.44),
            elbow: Offset(0.33, 0.55),
            hand: Offset(0.43, 0.38),
            hip: Offset(0.55, 0.63),
            knee: Offset(0.66, 0.66),
            ankle: Offset(0.67, 0.85),
          ),
        );
      case ExerciseMotionType.skullCrusher:
        return (
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.38, 0.41),
            hand: Offset(0.38, 0.25),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
          const _Pose(
            head: Offset(0.32, 0.56),
            shoulder: Offset(0.39, 0.59),
            elbow: Offset(0.38, 0.41),
            hand: Offset(0.28, 0.50),
            hip: Offset(0.58, 0.61),
            knee: Offset(0.68, 0.65),
            ankle: Offset(0.69, 0.85),
          ),
        );
      case ExerciseMotionType.pushUp:
        return (
          const _Pose(
            head: Offset(0.68, 0.48),
            shoulder: Offset(0.62, 0.54),
            elbow: Offset(0.62, 0.70),
            hand: Offset(0.63, 0.85),
            hip: Offset(0.44, 0.66),
            knee: Offset(0.31, 0.76),
            ankle: Offset(0.20, 0.85),
          ),
          const _Pose(
            head: Offset(0.69, 0.68),
            shoulder: Offset(0.62, 0.72),
            elbow: Offset(0.55, 0.72),
            hand: Offset(0.63, 0.85),
            hip: Offset(0.44, 0.77),
            knee: Offset(0.31, 0.81),
            ankle: Offset(0.20, 0.85),
          ),
        );
      case ExerciseMotionType.dips:
        return (
          const _Pose(
            head: Offset(0.48, 0.24),
            shoulder: Offset(0.48, 0.34),
            elbow: Offset(0.48, 0.49),
            hand: Offset(0.48, 0.63),
            hip: Offset(0.47, 0.58),
            knee: Offset(0.47, 0.73),
            ankle: Offset(0.44, 0.84),
          ),
          const _Pose(
            head: Offset(0.50, 0.38),
            shoulder: Offset(0.50, 0.48),
            elbow: Offset(0.40, 0.54),
            hand: Offset(0.48, 0.63),
            hip: Offset(0.47, 0.69),
            knee: Offset(0.47, 0.79),
            ankle: Offset(0.44, 0.85),
          ),
        );
      case ExerciseMotionType.squat:
        return (
          const _Pose(
            head: Offset(0.50, 0.20),
            shoulder: Offset(0.50, 0.30),
            elbow: Offset(0.45, 0.39),
            hand: Offset(0.49, 0.30),
            hip: Offset(0.49, 0.52),
            knee: Offset(0.50, 0.69),
            ankle: Offset(0.49, 0.85),
          ),
          const _Pose(
            head: Offset(0.48, 0.38),
            shoulder: Offset(0.46, 0.47),
            elbow: Offset(0.41, 0.55),
            hand: Offset(0.46, 0.46),
            hip: Offset(0.39, 0.67),
            knee: Offset(0.57, 0.68),
            ankle: Offset(0.49, 0.85),
          ),
        );
      case ExerciseMotionType.lunge:
        return (
          const _Pose(
            head: Offset(0.50, 0.20),
            shoulder: Offset(0.50, 0.30),
            elbow: Offset(0.50, 0.44),
            hand: Offset(0.50, 0.56),
            hip: Offset(0.50, 0.52),
            knee: Offset(0.52, 0.69),
            ankle: Offset(0.50, 0.85),
            farKnee: Offset(0.46, 0.69),
            farAnkle: Offset(0.44, 0.85),
          ),
          const _Pose(
            head: Offset(0.50, 0.33),
            shoulder: Offset(0.50, 0.43),
            elbow: Offset(0.50, 0.57),
            hand: Offset(0.50, 0.69),
            hip: Offset(0.49, 0.64),
            knee: Offset(0.62, 0.65),
            ankle: Offset(0.62, 0.85),
            farKnee: Offset(0.41, 0.82),
            farAnkle: Offset(0.31, 0.84),
          ),
        );
      case ExerciseMotionType.deadlift:
        return (
          const _Pose(
            head: Offset(0.50, 0.20),
            shoulder: Offset(0.50, 0.30),
            elbow: Offset(0.52, 0.43),
            hand: Offset(0.53, 0.55),
            hip: Offset(0.48, 0.52),
            knee: Offset(0.50, 0.69),
            ankle: Offset(0.49, 0.85),
          ),
          const _Pose(
            head: Offset(0.59, 0.38),
            shoulder: Offset(0.54, 0.46),
            elbow: Offset(0.56, 0.61),
            hand: Offset(0.57, 0.75),
            hip: Offset(0.39, 0.58),
            knee: Offset(0.51, 0.71),
            ankle: Offset(0.49, 0.85),
          ),
        );
      case ExerciseMotionType.hipThrust:
        return (
          const _Pose(
            head: Offset(0.32, 0.52),
            shoulder: Offset(0.38, 0.60),
            elbow: Offset(0.44, 0.66),
            hand: Offset(0.52, 0.74),
            hip: Offset(0.51, 0.80),
            knee: Offset(0.62, 0.66),
            ankle: Offset(0.66, 0.85),
          ),
          const _Pose(
            head: Offset(0.32, 0.52),
            shoulder: Offset(0.38, 0.60),
            elbow: Offset(0.45, 0.62),
            hand: Offset(0.53, 0.61),
            hip: Offset(0.53, 0.61),
            knee: Offset(0.64, 0.62),
            ankle: Offset(0.66, 0.85),
          ),
        );
      case ExerciseMotionType.legExtension:
        return (
          const _Pose(
            head: Offset(0.42, 0.30),
            shoulder: Offset(0.42, 0.40),
            elbow: Offset(0.44, 0.53),
            hand: Offset(0.46, 0.63),
            hip: Offset(0.45, 0.61),
            knee: Offset(0.57, 0.62),
            ankle: Offset(0.57, 0.83),
          ),
          const _Pose(
            head: Offset(0.42, 0.30),
            shoulder: Offset(0.42, 0.40),
            elbow: Offset(0.44, 0.53),
            hand: Offset(0.46, 0.63),
            hip: Offset(0.45, 0.61),
            knee: Offset(0.57, 0.62),
            ankle: Offset(0.73, 0.62),
          ),
        );
      case ExerciseMotionType.legCurl:
        return (
          const _Pose(
            head: Offset(0.42, 0.30),
            shoulder: Offset(0.42, 0.40),
            elbow: Offset(0.44, 0.53),
            hand: Offset(0.46, 0.63),
            hip: Offset(0.45, 0.61),
            knee: Offset(0.57, 0.62),
            ankle: Offset(0.73, 0.62),
          ),
          const _Pose(
            head: Offset(0.42, 0.30),
            shoulder: Offset(0.42, 0.40),
            elbow: Offset(0.44, 0.53),
            hand: Offset(0.46, 0.63),
            hip: Offset(0.45, 0.61),
            knee: Offset(0.57, 0.62),
            ankle: Offset(0.54, 0.83),
          ),
        );
      case ExerciseMotionType.calfRaise:
        return (
          const _Pose(
            head: Offset(0.50, 0.22),
            shoulder: Offset(0.50, 0.32),
            elbow: Offset(0.50, 0.46),
            hand: Offset(0.50, 0.58),
            hip: Offset(0.50, 0.54),
            knee: Offset(0.50, 0.70),
            ankle: Offset(0.50, 0.85),
          ),
          const _Pose(
            head: Offset(0.50, 0.16),
            shoulder: Offset(0.50, 0.26),
            elbow: Offset(0.50, 0.40),
            hand: Offset(0.50, 0.52),
            hip: Offset(0.50, 0.48),
            knee: Offset(0.50, 0.64),
            ankle: Offset(0.50, 0.79),
          ),
        );
      case ExerciseMotionType.bentOverRow:
        return (
          const _Pose(
            head: Offset(0.58, 0.36),
            shoulder: Offset(0.53, 0.44),
            elbow: Offset(0.54, 0.60),
            hand: Offset(0.55, 0.74),
            hip: Offset(0.39, 0.54),
            knee: Offset(0.46, 0.70),
            ankle: Offset(0.45, 0.85),
          ),
          const _Pose(
            head: Offset(0.58, 0.36),
            shoulder: Offset(0.53, 0.44),
            elbow: Offset(0.42, 0.42),
            hand: Offset(0.46, 0.54),
            hip: Offset(0.39, 0.54),
            knee: Offset(0.46, 0.70),
            ankle: Offset(0.45, 0.85),
          ),
        );
      case ExerciseMotionType.latPulldown:
        return (
          const _Pose(
            head: Offset(0.48, 0.36),
            shoulder: Offset(0.49, 0.45),
            elbow: Offset(0.51, 0.32),
            hand: Offset(0.53, 0.20),
            hip: Offset(0.48, 0.64),
            knee: Offset(0.58, 0.67),
            ankle: Offset(0.58, 0.85),
          ),
          const _Pose(
            head: Offset(0.48, 0.36),
            shoulder: Offset(0.49, 0.45),
            elbow: Offset(0.44, 0.55),
            hand: Offset(0.52, 0.43),
            hip: Offset(0.48, 0.64),
            knee: Offset(0.58, 0.67),
            ankle: Offset(0.58, 0.85),
          ),
        );
      case ExerciseMotionType.pullUp:
        return (
          const _Pose(
            head: Offset(0.50, 0.40),
            shoulder: Offset(0.50, 0.48),
            elbow: Offset(0.50, 0.32),
            hand: Offset(0.50, 0.15),
            hip: Offset(0.50, 0.66),
            knee: Offset(0.50, 0.77),
            ankle: Offset(0.48, 0.85),
          ),
          const _Pose(
            head: Offset(0.50, 0.21),
            shoulder: Offset(0.50, 0.30),
            elbow: Offset(0.44, 0.34),
            hand: Offset(0.50, 0.15),
            hip: Offset(0.50, 0.50),
            knee: Offset(0.50, 0.64),
            ankle: Offset(0.48, 0.76),
          ),
        );
      case ExerciseMotionType.seatedRow:
        return (
          const _Pose(
            head: Offset(0.42, 0.34),
            shoulder: Offset(0.44, 0.44),
            elbow: Offset(0.56, 0.49),
            hand: Offset(0.67, 0.54),
            hip: Offset(0.43, 0.64),
            knee: Offset(0.56, 0.66),
            ankle: Offset(0.68, 0.70),
          ),
          const _Pose(
            head: Offset(0.40, 0.34),
            shoulder: Offset(0.41, 0.44),
            elbow: Offset(0.35, 0.55),
            hand: Offset(0.47, 0.55),
            hip: Offset(0.43, 0.64),
            knee: Offset(0.56, 0.66),
            ankle: Offset(0.68, 0.70),
          ),
        );
      case ExerciseMotionType.overheadPress:
        return (
          const _Pose(
            head: Offset(0.49, 0.24),
            shoulder: Offset(0.50, 0.34),
            elbow: Offset(0.54, 0.44),
            hand: Offset(0.54, 0.32),
            hip: Offset(0.49, 0.54),
            knee: Offset(0.50, 0.70),
            ankle: Offset(0.49, 0.85),
          ),
          const _Pose(
            head: Offset(0.49, 0.24),
            shoulder: Offset(0.50, 0.34),
            elbow: Offset(0.51, 0.22),
            hand: Offset(0.51, 0.10),
            hip: Offset(0.49, 0.54),
            knee: Offset(0.50, 0.70),
            ankle: Offset(0.49, 0.85),
          ),
        );
      case ExerciseMotionType.lateralRaise:
      case ExerciseMotionType.frontRaise:
        return (
          const _Pose(
            head: Offset(0.48, 0.21),
            shoulder: Offset(0.49, 0.31),
            elbow: Offset(0.51, 0.45),
            hand: Offset(0.52, 0.58),
            hip: Offset(0.49, 0.53),
            knee: Offset(0.50, 0.70),
            ankle: Offset(0.49, 0.85),
          ),
          const _Pose(
            head: Offset(0.48, 0.21),
            shoulder: Offset(0.49, 0.31),
            elbow: Offset(0.61, 0.32),
            hand: Offset(0.72, 0.31),
            hip: Offset(0.49, 0.53),
            knee: Offset(0.50, 0.70),
            ankle: Offset(0.49, 0.85),
          ),
        );
      case ExerciseMotionType.bicepsCurl:
        return (
          const _Pose(
            head: Offset(0.48, 0.21),
            shoulder: Offset(0.48, 0.31),
            elbow: Offset(0.48, 0.46),
            hand: Offset(0.49, 0.60),
            hip: Offset(0.48, 0.53),
            knee: Offset(0.49, 0.70),
            ankle: Offset(0.48, 0.85),
          ),
          const _Pose(
            head: Offset(0.48, 0.21),
            shoulder: Offset(0.48, 0.31),
            elbow: Offset(0.49, 0.46),
            hand: Offset(0.57, 0.33),
            hip: Offset(0.48, 0.53),
            knee: Offset(0.49, 0.70),
            ankle: Offset(0.48, 0.85),
          ),
        );
      case ExerciseMotionType.tricepsPushdown:
        return (
          const _Pose(
            head: Offset(0.46, 0.22),
            shoulder: Offset(0.47, 0.32),
            elbow: Offset(0.49, 0.46),
            hand: Offset(0.57, 0.34),
            hip: Offset(0.46, 0.54),
            knee: Offset(0.48, 0.70),
            ankle: Offset(0.47, 0.85),
          ),
          const _Pose(
            head: Offset(0.46, 0.22),
            shoulder: Offset(0.47, 0.32),
            elbow: Offset(0.49, 0.46),
            hand: Offset(0.54, 0.61),
            hip: Offset(0.46, 0.54),
            knee: Offset(0.48, 0.70),
            ankle: Offset(0.47, 0.85),
          ),
        );
      case ExerciseMotionType.plank:
        return (
          const _Pose(
            head: Offset(0.68, 0.64),
            shoulder: Offset(0.61, 0.68),
            elbow: Offset(0.61, 0.82),
            hand: Offset(0.68, 0.84),
            hip: Offset(0.42, 0.72),
            knee: Offset(0.30, 0.78),
            ankle: Offset(0.20, 0.84),
          ),
          const _Pose(
            head: Offset(0.68, 0.63),
            shoulder: Offset(0.61, 0.67),
            elbow: Offset(0.61, 0.82),
            hand: Offset(0.68, 0.84),
            hip: Offset(0.42, 0.71),
            knee: Offset(0.30, 0.77),
            ankle: Offset(0.20, 0.84),
          ),
        );
      case ExerciseMotionType.legRaise:
        return (
          const _Pose(
            head: Offset(0.48, 0.26),
            shoulder: Offset(0.48, 0.35),
            elbow: Offset(0.48, 0.25),
            hand: Offset(0.48, 0.15),
            hip: Offset(0.48, 0.55),
            knee: Offset(0.49, 0.70),
            ankle: Offset(0.49, 0.84),
          ),
          const _Pose(
            head: Offset(0.48, 0.26),
            shoulder: Offset(0.48, 0.35),
            elbow: Offset(0.48, 0.25),
            hand: Offset(0.48, 0.15),
            hip: Offset(0.48, 0.55),
            knee: Offset(0.62, 0.52),
            ankle: Offset(0.74, 0.48),
          ),
        );
      case ExerciseMotionType.crunch:
        return (
          const _Pose(
            head: Offset(0.28, 0.78),
            shoulder: Offset(0.35, 0.81),
            elbow: Offset(0.31, 0.72),
            hand: Offset(0.29, 0.74),
            hip: Offset(0.52, 0.83),
            knee: Offset(0.62, 0.67),
            ankle: Offset(0.70, 0.84),
          ),
          const _Pose(
            head: Offset(0.40, 0.54),
            shoulder: Offset(0.42, 0.64),
            elbow: Offset(0.47, 0.60),
            hand: Offset(0.42, 0.52),
            hip: Offset(0.52, 0.82),
            knee: Offset(0.62, 0.67),
            ankle: Offset(0.70, 0.84),
          ),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ExerciseVectorPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.spec.motion != spec.motion;
}

class _TwoFrameNetworkPlayer extends StatefulWidget {
  final String startUrl;
  final String peakUrl;
  final AnimationController controller;
  final Widget fallback;

  const _TwoFrameNetworkPlayer({
    required this.startUrl,
    required this.peakUrl,
    required this.controller,
    required this.fallback,
  });

  @override
  State<_TwoFrameNetworkPlayer> createState() => _TwoFrameNetworkPlayerState();
}

class _TwoFrameNetworkPlayerState extends State<_TwoFrameNetworkPlayer> {
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    if (_hasError) return widget.fallback;

    return Container(
      color: const Color(0xFF111317),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            widget.startUrl,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) {
              if (!_hasError) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() => _hasError = true);
                });
              }
              return widget.fallback;
            },
          ),
          AnimatedBuilder(
            animation: widget.controller,
            builder: (_, child) {
              final t = Curves.easeInOut.transform(widget.controller.value);
              return Opacity(opacity: t, child: child);
            },
            child: Image.network(
              widget.peakUrl,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MultiFrameNetworkPlayer extends StatefulWidget {
  final List<String> frameUrls;
  final Widget fallback;

  const _MultiFrameNetworkPlayer({
    required this.frameUrls,
    required this.fallback,
  });

  @override
  State<_MultiFrameNetworkPlayer> createState() =>
      _MultiFrameNetworkPlayerState();
}

class _MultiFrameNetworkPlayerState extends State<_MultiFrameNetworkPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.frameUrls.length * 420),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return widget.fallback;

    return Container(
      color: const Color(0xFF111317),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) {
          final total = widget.frameUrls.length;
          final pos = _ctrl.value * total;
          final idx = pos.floor() % total;
          final nextIdx = (idx + 1) % total;
          final blend = Curves.easeInOut.transform(pos - pos.floor());

          return Stack(
            fit: StackFit.expand,
            children: List.generate(total, (i) {
              double opacity = 0.0;
              if (i == idx) {
                opacity = 1.0 - blend;
              } else if (i == nextIdx) {
                opacity = blend;
              }
              return Opacity(
                opacity: opacity,
                child: Image.network(
                  widget.frameUrls[i],
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) {
                    if (!_hasError) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _hasError = true);
                      });
                    }
                    return const SizedBox.shrink();
                  },
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _ActivationLegendChip extends StatelessWidget {
  final Color color;
  final String label;

  const _ActivationLegendChip({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: FitRexColors.text,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
