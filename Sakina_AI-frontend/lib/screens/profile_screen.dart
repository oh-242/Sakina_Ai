import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../widgets/glass_card.dart';
import '../main.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  bool _isSyncing = false;
  int _settingsTapCount = 0;
  bool _showMockSettings = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _syncAll() async {
    setState(() => _isSyncing = true);
    try {
      final appState = context.read<AppState>();
      await appState.syncAllHealthData().timeout(const Duration(seconds: 120));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data synced successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.user;
    final metrics = appState.metricsData?.metrics;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return Positioned(
                top: -80,
                left: MediaQuery.of(context).size.width / 2 - 200,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.transparent,
                    boxShadow: [
                      BoxShadow(
                        color: primary.withValues(alpha: 0.04 + (_glowController.value * 0.04)),
                        blurRadius: 120,
                        spreadRadius: 60,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 10),
                    _buildTopBar(context),
                    const SizedBox(height: 30),
                    _buildIdentityHeader(context, user, primary),
                    const SizedBox(height: 35),
                    _buildPersonalInfoSection(context, user),
                    const SizedBox(height: 35),
                    _buildPermissionsSection(context, appState, primary),
                    if (_showMockSettings) ...[
                      const SizedBox(height: 35),
                      _buildMockAcademicSettings(context, appState, primary),
                    ],
                    if (metrics != null) ...[
                      const SizedBox(height: 35),
                      _buildMetricsSummary(context, metrics, primary),
                    ],
                    const SizedBox(height: 35),
                    _buildAccountSection(context, appState),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final primary = Theme.of(context).colorScheme.primary;
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            _settingsTapCount++;
            if (_settingsTapCount >= 5) {
              _settingsTapCount = 0;
              setState(() => _showMockSettings = !_showMockSettings);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_showMockSettings
                      ? l10n.get('academicSettings')
                      : 'Academic settings hidden'),
                  duration: const Duration(seconds: 1),
                ),
              );
            }
            Future.delayed(const Duration(seconds: 2), () {
              _settingsTapCount = 0;
            });
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: onSurface.withValues(alpha: 0.08)),
            ),
            child: Icon(Icons.settings_outlined, color: onSurface.withValues(alpha: 0.6), size: 22),
          ),
        ),
        Text(
          l10n.get('personalProfile'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            letterSpacing: 2.5,
            color: onSurface.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.language, size: 22),
              color: primary,
              splashRadius: 18,
              tooltip: 'Language',
              onPressed: () {
                final current = localeNotifier.value;
                localeNotifier.value = current.languageCode == 'en'
                    ? const Locale('ar')
                    : const Locale('en');
              },
            ),
            IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode,
                color: primary,
                size: 22,
              ),
              onPressed: () {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIdentityHeader(BuildContext context, dynamic user, Color primary) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final l10n = AppLocalizations.of(context);
    final name = user?.name ?? 'User';
    final username = user?.username ?? '';

    return Column(
      children: [
        AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: primary.withValues(alpha: 0.4 + (_glowController.value * 0.4)),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.1 + (_glowController.value * 0.15)),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 52,
                backgroundColor: Theme.of(context).colorScheme.surface,
                child: Icon(Icons.person, size: 50, color: primary.withValues(alpha: 0.7)),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary.withValues(alpha: 0.25)),
          ),
          child: Text(
            '@$username',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: primary),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primary.withValues(alpha: 0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.6), blurRadius: 4)],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.get('digitalTwinActive'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: primary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection(BuildContext context, dynamic user) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(context, l10n.get('personalInfo')),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInfoField(context, label: l10n.get('email'), value: user?.email ?? '—', icon: Icons.email_outlined)),
              const SizedBox(width: 12),
              Expanded(child: _buildInfoField(context, label: l10n.get('sex'), value: user?.sex ?? '—', icon: Icons.people_outline)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInfoField(context, label: l10n.get('birthdate'), value: user?.birthdate ?? '—', icon: Icons.cake_outlined)),
              const SizedBox(width: 12),
              Expanded(child: _buildInfoField(context, label: l10n.get('role'), value: user?.role ?? '—', icon: Icons.badge_outlined)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(BuildContext context, {required String label, required String value, required IconData icon}) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: onSurface.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: onSurface.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: onSurface.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: onSurface.withValues(alpha: 0.5), fontSize: 10, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: onSurface, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPermissionsSection(BuildContext context, AppState appState, Color primary) {
    final healthAuth = appState.healthPermissionGranted;
    final healthAvail = appState.healthService.isAvailable;
    final screenTimeGranted = appState.screenTimePermissionGranted;
    final locationGranted = appState.locationPermissionGranted;
    final l10n = AppLocalizations.of(context);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(context, l10n.get('permissions')),
          const SizedBox(height: 16),
          _buildPermRow(
            context,
            icon: Icons.favorite_border,
            label: l10n.get('healthConnect'),
            status: healthAuth ? l10n.get('connected') : healthAvail ? l10n.get('tapToConnect') : l10n.get('notAvailable'),
            statusColor: healthAuth ? primary : healthAvail ? Colors.amber.shade600 : Colors.grey,
            onTap: healthAuth ? null : () async {
              await appState.healthService.checkExistingPermissions();
              if (appState.healthService.isAuthorized) {
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Health Connect connected!')),
                  );
                }
                return;
              }
              final ok = await appState.healthService.requestPermissions();
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? 'Health Connect connected!' : 'Health Connect unavailable or denied')),
                );
              }
            },
          ),
          _permDivider(context),
          _buildPermRow(
            context,
            icon: Icons.phone_android,
            label: l10n.get('screenTime'),
            status: screenTimeGranted ? l10n.get('granted') : l10n.get('tapToGrant'),
            statusColor: screenTimeGranted ? primary : Colors.amber.shade600,
            onTap: screenTimeGranted ? null : () async {
              final granted = await appState.screenTimeService.requestUsageAccess();
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(granted ? 'Usage access granted!' : 'Open Settings > Usage Access to enable')),
                );
              }
            },
          ),
          _permDivider(context),
          _buildPermRow(
            context,
            icon: Icons.location_on_outlined,
            label: l10n.get('location'),
            status: locationGranted ? l10n.get('granted') : l10n.get('tapToGrant'),
            statusColor: locationGranted ? primary : Colors.amber.shade600,
            onTap: locationGranted ? null : () async {
              final granted = await appState.commuteService.requestPermissions();
              if (mounted) {
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(granted ? 'Location granted!' : 'Location denied')),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _isSyncing ? null : _syncAll,
              icon: _isSyncing
                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.surface))
                  : const Icon(Icons.sync, size: 20),
              label: Text(_isSyncing ? l10n.get('syncing') : l10n.get('syncAllData')),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermRow(BuildContext context, {required IconData icon, required String label, required String status, required Color statusColor, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
            const SizedBox(width: 12),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(status, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: statusColor, fontSize: 11)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permDivider(BuildContext context) => Divider(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06), height: 1);

  Widget _buildMockAcademicSettings(BuildContext context, AppState appState, Color primary) {
    final mock = appState.mockAcademic;
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: Colors.amber.shade600, size: 18),
              const SizedBox(width: 8),
              Text(l10n.get('academicSettings'), style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.5, color: Colors.amber.shade600, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('HIDDEN', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.amber.shade600, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 16),
          _buildSliderRow(context, l10n.get('creditHours'), mock.creditHours.toDouble(), 0, 30, (v) { mock.creditHours = v.toInt(); setState(() {}); }),
          _buildSliderRow(context, l10n.get('gpa'), mock.gpa, 0, 4, (v) { mock.gpa = double.parse(v.toStringAsFixed(1)); setState(() {}); }),
          _buildSliderRow(context, l10n.get('blackboardPercent'), mock.blackboardPerformance * 100, 0, 100, (v) { mock.blackboardPerformance = v / 100; setState(() {}); }, display: '${(mock.blackboardPerformance * 100).toInt()}%'),
          _buildSliderRow(context, l10n.get('absences'), mock.absences.toDouble(), 0, 20, (v) { mock.absences = v.toInt(); setState(() {}); }),
          _buildSliderRow(context, l10n.get('resilience'), mock.stressResilience.toDouble(), 1, 5, (v) { mock.stressResilience = v.toInt(); setState(() {}); }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: () {
                appState.syncAcademicData();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Academic data updated!')));
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade600, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: Text(l10n.get('applyAcademicChanges'), style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderRow(BuildContext context, String label, double value, double min, double max, ValueChanged<double> onChanged, {String? display}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)))),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: Colors.amber.shade600,
                thumbColor: Colors.amber.shade600,
                inactiveTrackColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                trackHeight: 3,
              ),
              child: Slider(value: value, min: min, max: max, divisions: ((max - min) * 2).toInt(), onChanged: onChanged),
            ),
          ),
          SizedBox(width: 40, child: Text(display ?? '${value.toInt()}', textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.amber.shade600))),
        ],
      ),
    );
  }

  Widget _buildMetricsSummary(BuildContext context, dynamic metrics, Color primary) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel(context, 'CURRENT METRICS'),
          const SizedBox(height: 16),
          _buildMetricRow(context, l10n.get('sleepSummary'), '${metrics.sleepDuration.toStringAsFixed(1)}h', '${metrics.sleepQuality.toStringAsFixed(1)}/10 quality'),
          _metricDivider(context),
          _buildMetricRow(context, l10n.get('heartRateSummary'), '${metrics.heartRateFluctuations.toInt()} BPM', 'Resting average'),
          _metricDivider(context),
          _buildMetricRow(context, l10n.get('activitySummary'), '${(metrics.physicalActivity * 100).toInt()}%', 'Normalized level'),
          _metricDivider(context),
          _buildMetricRow(context, l10n.get('screenTimeSummary'), '${metrics.screenTime.toStringAsFixed(1)}h/day', '${metrics.negativePhoneUsage.toStringAsFixed(1)}h social'),
          _metricDivider(context),
          _buildMetricRow(context, l10n.get('commuteSummary'), '${metrics.commuteHoursPerWeek.toStringAsFixed(1)}h/wk', 'Transit time'),
          _metricDivider(context),
          _buildMetricRow(context, l10n.get('resilienceSummary'), '${metrics.stressResilience}/5', metrics.stressResilience >= 4 ? 'High' : metrics.stressResilience >= 2 ? 'Moderate' : 'Low'),
        ],
      ),
    );
  }

  Widget _buildMetricRow(BuildContext context, String label, String value, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600)),
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricDivider(BuildContext context) => Divider(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06), height: 20);

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 1.5, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5), fontWeight: FontWeight.w600));
  }

  Widget _buildAccountSection(BuildContext context, AppState appState) {
    final error = Theme.of(context).colorScheme.error;
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildAccountAction(context, Icons.info_outline, l10n.get('aboutSakinaAI'), () {}),
          _accountDivider(context),
          _buildAccountAction(context, Icons.logout, l10n.get('signOut'), () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                title: Text(l10n.get('signOut'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                content: Text(l10n.get('signOutMessage'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.get('cancel'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)))),
                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.get('signOut'), style: TextStyle(color: error))),
                ],
              ),
            );
            if (confirmed == true) await appState.logout();
          }, color: error),
        ],
      ),
    );
  }

  Widget _buildAccountAction(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
            const SizedBox(width: 14),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color ?? Theme.of(context).colorScheme.onSurface))),
            Icon(Icons.chevron_right, size: 20, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
          ],
        ),
      ),
    );
  }

  Widget _accountDivider(BuildContext context) => Divider(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06), height: 1);
}
