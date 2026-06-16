import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getStressColor(BuildContext context, double stress) {
    if (stress < 50) return Theme.of(context).colorScheme.primary;
    if (stress < 75) return AppTheme.lightAmber;
    return Theme.of(context).colorScheme.error;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final burnoutRisk = appState.burnoutRisk;
    final metrics = appState.metricsData?.metrics;
    final tasks = appState.taskItems;
    final l10n = AppLocalizations.of(context);

    final stressLevel = burnoutRisk?.riskScore ?? 0.0;
    final stressColor = _getStressColor(context, stressLevel);

    final heartRate = metrics?.heartRateFluctuations ?? 0.0;
    final sleepDuration = metrics?.sleepDuration ?? 0.0;
    final screenTime = metrics?.screenTime ?? 0.0;
    final activeTaskCount = tasks.where((t) => !t.completed).length;
    final resilience = metrics?.stressResilience ?? 3;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.get('sakina'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.get('digitalTwinHome'),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      isDark ? Icons.light_mode : Icons.dark_mode,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () {
                      themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      height: 120,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.monitor_heart_outlined,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              size: 24),
                          const Spacer(),
                          Text(l10n.get('biometrics'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            '${heartRate.toInt()} ${l10n.get('bpm')}, ${sleepDuration.toStringAsFixed(1)}${l10n.get('hSleep')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GlassCard(
                      height: 120,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.assignment_outlined,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              size: 24),
                          const Spacer(),
                          Text(l10n.get('workload'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            '$activeTaskCount ${activeTaskCount == 1 ? l10n.get('activeTask') : l10n.get('activeTasks')}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              SizedBox(
                height: 380,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 0,
                      bottom: 40,
                      left: 20,
                      right: 20,
                      child: Image.asset(
                        isDark ? 'assets/images/digital_twin_dark.png' : 'assets/images/digital_twin_light.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
                              Theme.of(context).scaffoldBackgroundColor,
                            ],
                            stops: const [0.0, 0.6, 0.8, 1.0],
                          ),
                        ),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: const Alignment(0, 0.2),
                                  radius: 0.6,
                                  colors: [
                                    stressColor.withValues(alpha: 0.0),
                                    stressColor.withValues(alpha: 0.15 + (_pulseController.value * 0.1)),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.3, 0.7, 1.0],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: stressColor.withValues(alpha: 0.1 + (_pulseController.value * 0.15)),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: stressColor.withValues(alpha: 0.05 + (_pulseController.value * 0.05)),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(
                      width: 300,
                      height: 300,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: stressLevel / 100),
                        duration: const Duration(seconds: 2),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return CircularProgressIndicator(
                            value: value,
                            strokeWidth: 3,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(stressColor),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${stressLevel.toInt()}%',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: stressColor,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: stressColor.withValues(alpha: 0.5),
                                  blurRadius: 15,
                                )
                              ],
                            ),
                          ),
                          Text(
                            l10n.get('burnout'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: stressColor,
                              letterSpacing: 3,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            l10n.get('risk'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: stressColor,
                              letterSpacing: 2,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: GlassCard(
                      height: 120,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.phone_android,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              size: 24),
                          const Spacer(),
                          Text(l10n.get('screenTime'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            '${screenTime.toStringAsFixed(1)}${l10n.get('hPerDay')}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GlassCard(
                      height: 120,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.mood,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              size: 24),
                          const Spacer(),
                          Text(l10n.get('mood'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.2)),
                          const SizedBox(height: 4),
                          Text(
                            resilience >= 4 ? l10n.get('resilient') : resilience >= 2 ? l10n.get('steady') : l10n.get('fragile'),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}
