import 'package:flutter/material.dart';
import 'screens/calories_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/workout_screen.dart';
import 'state/fit_rex_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FitRexApp());
}

class FitRexApp extends StatelessWidget {
  const FitRexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fit-Rex',
      debugShowCheckedModeBanner: false,
      theme: buildFitRexTheme(),
      home: const FitRexShell(),
    );
  }
}

class FitRexShell extends StatefulWidget {
  const FitRexShell({super.key});

  @override
  State<FitRexShell> createState() => _FitRexShellState();
}

class _FitRexShellState extends State<FitRexShell>
    with WidgetsBindingObserver {
  final FitRexStore _store = FitRexStore();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store.load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.dispose();
    super.dispose();
  }

  void _goTab(int index, {bool resetToRoot = false}) {
    if (resetToRoot && index == 1 && _store.hasActiveWorkout && !_store.workoutMinimized) {
      _store.minimizeActiveWorkout();
    }
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final pages = [
          HomeScreen(
            store: _store,
            onStartWorkout: () => _goTab(1),
            onOpenCalories: () => _goTab(3),
          ),
          WorkoutScreen(
            store: _store,
            onWorkoutFinished: () => _goTab(2),
          ),
          HistoryScreen(store: _store),
          CaloriesScreen(store: _store),
        ];

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: IndexedStack(index: _tab, children: pages),
              ),
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_store.hasActiveWorkout && (_tab != 1 || _store.workoutMinimized))
                _ActiveWorkoutMiniBar(
                  workoutName: _store.activeWorkoutName,
                  elapsed: _store.formattedWorkoutElapsed,
                  completedSets: _store.completedSets,
                  totalSets: _store.totalSets,
                  onResume: () {
                    _store.resumeActiveWorkout();
                    _goTab(1);
                  },
                  onFinish: () {
                    if (_store.exercises.isEmpty) {
                      _store.cancelActiveWorkout();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: FitRexColors.cardAlt,
                          content: Text('Boş antrenman sonlandırıldı.'),
                        ),
                      );
                      return;
                    }
                    confirmAndFinishWorkout(context, _store, () => _goTab(2));
                  },
                ),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF0D0E12),
                  border: Border(top: BorderSide(color: FitRexColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: NavigationBar(
                    selectedIndex: _tab,
                    onDestinationSelected: (i) => _goTab(i, resetToRoot: true),
                    height: 64,
                    backgroundColor: const Color(0xFF0D0E12),
                    indicatorColor: FitRexColors.gold.withValues(alpha: 0.16),
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded, color: FitRexColors.gold),
                        label: 'Ana Sayfa',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.fitness_center_outlined),
                        selectedIcon:
                            Icon(Icons.fitness_center_rounded, color: FitRexColors.gold),
                        label: 'Antrenman',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.calendar_month_outlined),
                        selectedIcon:
                            Icon(Icons.calendar_month_rounded, color: FitRexColors.gold),
                        label: 'Geçmiş',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.local_fire_department_outlined),
                        selectedIcon: Icon(Icons.local_fire_department_rounded,
                            color: FitRexColors.gold),
                        label: 'Kalori',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActiveWorkoutMiniBar extends StatelessWidget {
  final String workoutName;
  final String elapsed;
  final int completedSets;
  final int totalSets;
  final VoidCallback onResume;
  final VoidCallback onFinish;

  const _ActiveWorkoutMiniBar({
    required this.workoutName,
    required this.elapsed,
    required this.completedSets,
    required this.totalSets,
    required this.onResume,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FitRexColors.card,
      child: InkWell(
        onTap: onResume,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: FitRexColors.gold, width: 1.5)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: FitRexColors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          workoutName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                        Text(
                          '$elapsed · $completedSets/$totalSets set · Devam ediyor',
                          style: const TextStyle(
                              color: FitRexColors.gold,
                              fontSize: 11.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: onFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FitRexColors.gold,
                      foregroundColor: const Color(0xFF111317),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Bitir ✓',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 12.5)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
