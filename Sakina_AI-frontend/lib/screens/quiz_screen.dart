import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../models/metrics.dart';
import '../widgets/glass_card.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _commuteController = TextEditingController();
  final _workHoursController = TextEditingController();
  final _extraHoursController = TextEditingController();
  double _resilience = 3;
  String _employmentStatus = 'None';
  bool _submitting = false;

  final List<String> _employmentOptions = [
    'None',
    'Student',
    'Part-time',
    'Full-time',
    'Freelancer',
    'Intern',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prefillFromMetrics();
    });
  }

  void _prefillFromMetrics() {
    final appState = context.read<AppState>();
    final m = appState.metricsData?.metrics;
    if (m == null) return;

    if (m.commuteHoursPerWeek > 0) {
      _commuteController.text = m.commuteHoursPerWeek.toStringAsFixed(1);
    }
    if (m.workHoursOutsideSchool > 0) {
      _workHoursController.text = m.workHoursOutsideSchool.toStringAsFixed(1);
    }
    if (m.employmentStatus.isNotEmpty) {
      _employmentStatus = m.employmentStatus;
    }
    if (m.stressResilience >= 1 && m.stressResilience <= 5) {
      _resilience = m.stressResilience.toDouble();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _commuteController.dispose();
    _workHoursController.dispose();
    _extraHoursController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState appState) async {
    setState(() => _submitting = true);

    final commuteHours = double.tryParse(_commuteController.text.trim()) ?? 0;
    final workHours = double.tryParse(_workHoursController.text.trim()) ?? 0;
    final extraHours = double.tryParse(_extraHoursController.text.trim()) ?? 0;
    final totalWorkHours = (workHours + extraHours).clamp(0.0, 168.0);

    final existing = appState.metricsData?.metrics;
    final request = MetricsRequest(
      creditHours: existing?.creditHours ?? appState.mockAcademic.creditHours,
      gpa: existing?.gpa ?? appState.mockAcademic.gpa,
      blackboardPerformance: existing?.blackboardPerformance ?? appState.mockAcademic.blackboardPerformance,
      absences: existing?.absences ?? appState.mockAcademic.absences,
      sleepDuration: existing?.sleepDuration ?? 0,
      sleepQuality: existing?.sleepQuality ?? 0,
      heartRateFluctuations: existing?.heartRateFluctuations ?? 0,
      physicalActivity: existing?.physicalActivity ?? 0,
      screenTime: existing?.screenTime ?? 0,
      negativePhoneUsage: existing?.negativePhoneUsage ?? 0,
      commuteHoursPerWeek: commuteHours > 0 ? commuteHours : (existing?.commuteHoursPerWeek ?? 0),
      employmentStatus: _employmentStatus,
      workHoursOutsideSchool: totalWorkHours > 0 ? totalWorkHours : (existing?.workHoursOutsideSchool ?? 0),
      stressResilience: _resilience.toInt(),
    );

    try {
      await appState.updateMetrics(request);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).get('responsesSaved'))),
      );
      Navigator.of(context).pop();
      appState.refreshAIData();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).get('failedToSave'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final hasLocation = appState.locationPermissionGranted;
    final autoCommute = appState.metricsData?.metrics.commuteHoursPerWeek ?? 0;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.get('weeklyMentalReflection')),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.get('quizDescription'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: onSurface.withValues(alpha: 0.6),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            _buildSection(
              context: context,
              icon: Icons.directions_car_outlined,
              title: l10n.get('commuteHoursPerWeek'),
              subtitle: l10n.get('commuteSubtitle'),
              primary: primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasLocation && autoCommute > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Icon(Icons.gps_fixed, size: 14, color: primary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${l10n.get('autoDetected')}: ${autoCommute.toStringAsFixed(1)} ${l10n.get('hrsPerWeek')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: primary.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  _buildNumberField(
                    controller: _commuteController,
                    hint: 'e.g. 5.0',
                    label: l10n.get('hours'),
                    suffix: l10n.get('hrsPerWeek'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildSection(
              context: context,
              icon: Icons.work_outline,
              title: l10n.get('employment'),
              subtitle: l10n.get('employmentSubtitle'),
              primary: primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDropdown(
                    value: _employmentStatus,
                    options: _employmentOptions,
                    onChanged: (v) {
                      if (v != null) setState(() => _employmentStatus = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildNumberField(
                    controller: _workHoursController,
                    hint: 'e.g. 15',
                    label: l10n.get('hours'),
                    suffix: l10n.get('hrsPerWeek'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _buildSection(
              context: context,
              icon: Icons.shield_outlined,
              title: l10n.get('resilienceToStress'),
              subtitle: l10n.get('resilienceSubtitle'),
              primary: primary,
              child: _buildResilienceSlider(primary),
            ),

            const SizedBox(height: 20),

            _buildSection(
              context: context,
              icon: Icons.sports_esports_outlined,
              title: l10n.get('workOutsideSchool'),
              subtitle: l10n.get('workOutsideSchoolSubtitle'),
              primary: primary,
              child: _buildNumberField(
                controller: _extraHoursController,
                hint: 'e.g. 8',
                label: l10n.get('hours'),
                suffix: l10n.get('hrsPerWeek'),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : () => _submit(appState),
                icon: _submitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      )
                    : const Icon(Icons.check, size: 22),
                label: Text(
                  _submitting ? l10n.get('saving') : l10n.get('saveResponses'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                  shadowColor: primary.withValues(alpha: 0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primary,
    required Widget child,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onSurface.withValues(alpha: 0.5),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String hint,
    required String label,
    String? suffix,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: onSurface, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: onSurface.withValues(alpha: 0.3)),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              filled: true,
              fillColor: onSurface.withValues(alpha: 0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: onSurface.withValues(alpha: 0.15)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: onSurface.withValues(alpha: 0.15)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
        if (suffix != null) ...[
          const SizedBox(width: 8),
          Text(
            suffix,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: onSurface.withValues(alpha: 0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _employmentOptions.contains(value) ? value : 'None',
          isExpanded: true,
          dropdownColor: Theme.of(context).scaffoldBackgroundColor,
          style: TextStyle(color: onSurface, fontSize: 15),
          items: options.map((o) {
            return DropdownMenuItem(value: o, child: Text(o));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildResilienceSlider(Color primary) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.get('veryLow'), l10n.get('low'), l10n.get('moderate'), l10n.get('high'), l10n.get('veryHigh')];

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: primary,
            thumbColor: primary,
            inactiveTrackColor: onSurface.withValues(alpha: 0.1),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 22),
            overlayColor: primary.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: _resilience,
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) => setState(() => _resilience = v),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (i) {
            final active = i + 1 == _resilience.toInt();
            return Text(
              labels[i],
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: active ? primary : onSurface.withValues(alpha: 0.4),
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                fontSize: 11,
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            '${_resilience.toInt()} / 5',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
