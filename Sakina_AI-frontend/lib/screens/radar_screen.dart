import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../models/conflict_zone.dart' as api;
import '../models/environmental_influence.dart' as api;
import '../models/recommendation.dart' as api;
import '../widgets/glass_card.dart';

enum UiSeverity { low, medium, high, critical }

class RadarConflictPoint {
  final String title;
  final String description;
  final String category;
  final UiSeverity severity;
  final double radarAngle;
  final double radarRadius;

  const RadarConflictPoint({
    required this.title,
    required this.description,
    required this.category,
    required this.severity,
    required this.radarAngle,
    required this.radarRadius,
  });
}

class UiEnvironmentalRisk {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const UiEnvironmentalRisk({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

UiSeverity _mapSeverity(String s) {
  switch (s.toUpperCase()) {
    case 'CRITICAL': return UiSeverity.critical;
    case 'HIGH': return UiSeverity.high;
    case 'MEDIUM': return UiSeverity.medium;
    default: return UiSeverity.low;
  }
}

Color _categoryColor(String category) {
  switch (category.toUpperCase()) {
    case 'ACADEMIC': return Colors.amber.shade600;
    case 'HEALTH': return const Color(0xFFEF4444);
    case 'DIGITAL': return const Color(0xFF3B82F6);
    case 'WORK_LIFE': return const Color(0xFF8B5CF6);
    default: return Colors.grey;
  }
}

IconData _influenceIcon(String category) {
  switch (category.toUpperCase()) {
    case 'LIFESTYLE': return Icons.bedtime_outlined;
    case 'DIGITAL': return Icons.phone_android;
    case 'SOCIAL': return Icons.people_outline;
    case 'ACADEMIC': return Icons.school_outlined;
    default: return Icons.info_outline;
  }
}

Color _severityColor(UiSeverity s) {
  switch (s) {
    case UiSeverity.critical: return const Color(0xFFFF4466);
    case UiSeverity.high: return const Color(0xFFEF4444);
    case UiSeverity.medium: return Colors.amber.shade600;
    case UiSeverity.low: return const Color(0xFF2DD4BF);
  }
}

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> with TickerProviderStateMixin {
  late AnimationController _scanController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  List<RadarConflictPoint> _buildConflictPoints(List<api.ApiConflictZone> zones) {
    return zones.asMap().entries.map((entry) {
      final i = entry.key;
      final z = entry.value;
      final angleStep = (2 * pi) / zones.length;
      return RadarConflictPoint(
        title: z.title,
        description: z.description,
        category: z.category,
        severity: _mapSeverity(z.severity),
        radarAngle: i * angleStep,
        radarRadius: 0.55 + (0.35 * (i % 3) / 3),
      );
    }).toList();
  }

  List<UiEnvironmentalRisk> _buildEnvRisks(List<api.EnvironmentalInfluence> influences) {
    return influences.map((inf) {
      return UiEnvironmentalRisk(
        title: inf.title,
        description: inf.description,
        icon: _influenceIcon(inf.category),
        color: _severityColor(_mapSeverity(inf.severity)),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final primary = Theme.of(context).colorScheme.primary;
    final conflictZones = appState.conflictZones;
    final envInfluences = appState.environmentalInfluences;
    final recommendations = appState.recommendations;

    final conflictPoints = conflictZones != null
        ? _buildConflictPoints(conflictZones.zones)
        : <RadarConflictPoint>[];
    final envRisks = envInfluences != null
        ? _buildEnvRisks(envInfluences.influences)
        : <UiEnvironmentalRisk>[];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                _buildHeader(context, primary),
                const SizedBox(height: 25),
                _buildRadarCanvas(context, conflictPoints, primary),
                const SizedBox(height: 35),
                _buildConflictTimeline(context, conflictPoints),
                const SizedBox(height: 35),
                _buildEnvironmentalScan(context, envRisks),
                if (recommendations != null && recommendations.recommendations.isNotEmpty) ...[
                  const SizedBox(height: 35),
                  _buildSafePathSummary(context, recommendations, primary),
                ],
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.get('predictiveRadar'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.get('hourForwardScan'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: primary,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary,
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.6),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRadarCanvas(BuildContext context, List<RadarConflictPoint> conflicts, Color primary) {
    final surface = Theme.of(context).colorScheme.onSurface;
    final error = Theme.of(context).colorScheme.error;
    final amber = Colors.amber.shade600;
    final textDir = Directionality.of(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_scanController, _pulseController]),
      builder: (context, child) {
        return GlassCard(
          padding: const EdgeInsets.all(10),
          child: AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: RadarPainter(
                sweepAngle: _scanController.value * 2 * pi,
                pulseValue: _pulseController.value,
                conflicts: conflicts,
                primaryColor: primary,
                onSurfaceColor: surface,
                errorColor: error,
                amberColor: amber,
                textDirection: textDir,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildConflictTimeline(BuildContext context, List<RadarConflictPoint> conflicts) {
    final l10n = AppLocalizations.of(context);
    if (conflicts.isEmpty) {
      return GlassCard(
        height: 100,
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            l10n.get('submitMetricsForPredictions'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.get('conflictTimeline'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            letterSpacing: 1.5,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 15),
        ...conflicts.map((c) => _buildConflictCard(context, c)),
      ],
    );
  }

  Widget _buildConflictCard(BuildContext context, RadarConflictPoint conflict) {
    final severityColor = _severityColor(conflict.severity);
    final severityLabel = conflict.severity.name.toUpperCase();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: severityColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    severityLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: severityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _categoryColor(conflict.category).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _categoryColor(conflict.category).withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    conflict.category,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _categoryColor(conflict.category),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              conflict.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              conflict.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnvironmentalScan(BuildContext context, List<UiEnvironmentalRisk> risks) {
    if (risks.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.get('environmentalScan'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            letterSpacing: 1.5,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 15),
        ...risks.map((r) => _buildEnvRiskCard(context, r)),
      ],
    );
  }

  Widget _buildEnvRiskCard(BuildContext context, UiEnvironmentalRisk risk) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: risk.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(risk.icon, color: risk.color, size: 22),
            ),
            const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      risk.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                    Text(
                      risk.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafePathSummary(BuildContext context, api.RecommendationResponse recs, Color primary) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.route_outlined, color: primary, size: 20),
            const SizedBox(width: 8),
            Text(
              l10n.get('aiRecommendations'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                letterSpacing: 1.5,
                color: primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...recs.recommendations.take(3).map((r) => _buildRecCard(context, r, primary)),
      ],
    );
  }

  Widget _buildRecCard(BuildContext context, api.Recommendation rec, Color primary) {
    Color priorityColor;
    switch (rec.priority.toUpperCase()) {
      case 'URGENT': priorityColor = const Color(0xFFEF4444); break;
      case 'HIGH': priorityColor = Colors.amber.shade600; break;
      default: priorityColor = primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: primary, size: 20),
                const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rec.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: priorityColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    rec.priority,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: priorityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rec.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                height: 1.4,
              ),
            ),
            if (rec.actionableInsight.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                    child: Text(
                      rec.actionableInsight,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RadarPainter extends CustomPainter {
  final double sweepAngle;
  final double pulseValue;
  final List<RadarConflictPoint> conflicts;
  final Color primaryColor;
  final Color onSurfaceColor;
  final Color errorColor;
  final Color amberColor;
  final TextDirection textDirection;

  RadarPainter({
    required this.sweepAngle,
    required this.pulseValue,
    required this.conflicts,
    required this.primaryColor,
    required this.onSurfaceColor,
    required this.errorColor,
    required this.amberColor,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2 - 10;

    for (int i = 1; i <= 3; i++) {
      final r = maxRadius * (i / 3);
      final ringPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.06 + (pulseValue * 0.03))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, r, ringPaint);
    }

    final crossPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.05)
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(center.dx, center.dy - maxRadius),
      Offset(center.dx, center.dy + maxRadius),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx - maxRadius, center.dy),
      Offset(center.dx + maxRadius, center.dy),
      crossPaint,
    );

    _drawDayLabels(canvas, center, maxRadius);

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweepAngle - 0.8,
        endAngle: sweepAngle,
        colors: [
          Colors.transparent,
          primaryColor.withValues(alpha: 0.0),
          primaryColor.withValues(alpha: 0.15),
        ],
        stops: const [0.0, 0.3, 1.0],
        transform: GradientRotation(sweepAngle - 0.8),
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius, sweepPaint);

    final lineEnd = Offset(
      center.dx + maxRadius * cos(sweepAngle),
      center.dy + maxRadius * sin(sweepAngle),
    );
    final linePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          primaryColor.withValues(alpha: 0.0),
          primaryColor.withValues(alpha: 0.6),
        ],
      ).createShader(Rect.fromPoints(center, lineEnd))
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(center, lineEnd, linePaint);

    final centerDot = Paint()
      ..color = primaryColor.withValues(alpha: 0.5 + (pulseValue * 0.5));
    canvas.drawCircle(center, 4, centerDot);

    final centerGlow = Paint()
      ..color = primaryColor.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, 6, centerGlow);

    for (final conflict in conflicts) {
      final r = maxRadius * conflict.radarRadius;
      final x = center.dx + r * cos(conflict.radarAngle);
      final y = center.dy + r * sin(conflict.radarAngle);
      final pos = Offset(x, y);

      Color dotColor;
      double dotSize;
      switch (conflict.severity) {
        case UiSeverity.low:
          dotColor = primaryColor;
          dotSize = 4;
        case UiSeverity.medium:
          dotColor = amberColor;
          dotSize = 5;
        case UiSeverity.high:
          dotColor = errorColor;
          dotSize = 5.5;
        case UiSeverity.critical:
          dotColor = const Color(0xFFFF4466);
          dotSize = 6;
      }

      final glowPaint = Paint()
        ..color = dotColor.withValues(alpha: 0.15 + (pulseValue * 0.15))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(pos, dotSize + 4, glowPaint);

      final outlinePaint = Paint()
        ..color = dotColor.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(pos, dotSize + 2, outlinePaint);

      final dotPaint = Paint()..color = dotColor;
      canvas.drawCircle(pos, dotSize, dotPaint);
    }
  }

  void _drawDayLabels(Canvas canvas, Offset center, double maxRadius) {
    final labels = ['24H', '48H', '72H'];
    for (int i = 0; i < labels.length; i++) {
      final r = maxRadius * ((i + 1) / 3);
      final textSpan = TextSpan(
        text: labels[i],
        style: TextStyle(
          color: onSurfaceColor.withValues(alpha: 0.4),
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: textDirection == TextDirection.rtl
            ? ui.TextDirection.rtl
            : ui.TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          center.dx + r - textPainter.width - 4,
          center.dy - maxRadius + r - textPainter.height - 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) {
    return oldDelegate.sweepAngle != sweepAngle ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.textDirection != textDirection;
  }
}
