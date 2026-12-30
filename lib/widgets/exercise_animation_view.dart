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

enum _EquipType {
  barbell,
  dumbbell,
  cable,
  machine,
  bodyweight,
  pullupBar,
}

class ExerciseMotionSpec {
  final ExerciseMotionType motion;
  final _MuscleZone zone;
  final _EquipType equip;
  final String formTip;

  const ExerciseMotionSpec({
    required this.motion,
    required this.zone,
    required this.equip,
    required this.formTip,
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

ExerciseMotionSpec classifyExerciseMotion(String name, String region) {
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
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, _) {
                final t = Curves.easeInOut.transform(_ctrl.value);
                return CustomPaint(
                  painter: _ExerciseVectorPainter(spec: spec, t: t),
                );
              },
            ),
          ),
          if (widget.showCaption)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: FitRexColors.cardAlt,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(13)),
                border: Border(top: BorderSide(color: FitRexColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: FitRexColors.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      spec.zoneLabel,
                      style: const TextStyle(
                        color: FitRexColors.gold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      spec.formTip,
                      style: const TextStyle(
                        color: FitRexColors.muted,
                        fontSize: 11.5,
                      ),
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

    final bodyPaint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final mutedLimbPaint = Paint()
      ..color = const Color(0xFF6B7280)
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final highlightPaint = Paint()
      ..color = FitRexColors.gold
      ..strokeWidth = 8.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Far leg if split stance (e.g. Lunge)
    if (pose.farKnee != null && pose.farAnkle != null) {
      canvas.drawLine(p(pose.hip), p(pose.farKnee!), mutedLimbPaint);
      canvas.drawLine(p(pose.farKnee!), p(pose.farAnkle!), mutedLimbPaint);
    }

    // Legs
    final legPaint =
        spec.zone == _MuscleZone.legs ? highlightPaint : bodyPaint;
    canvas.drawLine(p(pose.hip), p(pose.knee), legPaint);
    canvas.drawLine(p(pose.knee), p(pose.ankle), legPaint);

    // Torso
    final torsoPaint = (spec.zone == _MuscleZone.chest ||
            spec.zone == _MuscleZone.back ||
            spec.zone == _MuscleZone.core)
        ? highlightPaint
        : bodyPaint;
    canvas.drawLine(p(pose.shoulder), p(pose.hip), torsoPaint);

    // Arms
    final upperArmPaint = (spec.zone == _MuscleZone.shoulders ||
            spec.zone == _MuscleZone.biceps ||
            spec.zone == _MuscleZone.triceps)
        ? highlightPaint
        : bodyPaint;
    final forearmPaint = (spec.zone == _MuscleZone.biceps ||
            spec.zone == _MuscleZone.triceps)
        ? highlightPaint
        : bodyPaint;
    canvas.drawLine(p(pose.shoulder), p(pose.elbow), upperArmPaint);
    canvas.drawLine(p(pose.elbow), p(pose.hand), forearmPaint);

    // Head
    final headFill = Paint()..color = const Color(0xFFE5E7EB);
    canvas.drawCircle(p(pose.head), size.height * 0.068, headFill);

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
      // Olympic circular plate + barbell shaft
      canvas.drawCircle(handPx, 12.5, platePaint);
      canvas.drawCircle(handPx, 12.5, plateRimPaint);
      canvas.drawCircle(handPx, 4.2, darkHubPaint);
      canvas.drawLine(
        handPx + const Offset(-14, 0),
        handPx + const Offset(14, 0),
        barPaint,
      );
      canvas.drawCircle(handPx, 2.5, darkHubPaint);
    } else if (spec.equip == _EquipType.dumbbell) {
      // Classic two-sided dumbbell: [|===|]
      canvas.drawLine(
        handPx + const Offset(-9, 0),
        handPx + const Offset(9, 0),
        barPaint,
      );
      for (final dx in [-9.0, 9.0]) {
        final rect = Rect.fromCenter(
          center: handPx + Offset(dx, 0),
          width: 5.5,
          height: 14,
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
