import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';
import '../models/task_item.dart';
import '../models/metrics.dart';
import '../widgets/glass_card.dart';
import 'quiz_screen.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final TextEditingController _taskController = TextEditingController();
  DateTime? _taskDeadline;
  bool _showAddTask = false;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask(AppState appState) async {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;

    final deadline = _taskDeadline ?? DateTime.now().add(const Duration(days: 1));
    final task = TaskItem(
      title: title,
      description: null,
      deadline: DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(deadline),
      completed: false,
    );

    try {
      await appState.addTask(task);
      if (!mounted) return;
      _taskController.clear();
      setState(() {
        _taskDeadline = null;
        _showAddTask = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add task: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _taskDeadline ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_taskDeadline ?? now),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(context).colorScheme,
            ),
            child: child!,
          );
        },
      );
      if (time != null) {
        setState(() {
          _taskDeadline = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final primary = Theme.of(context).colorScheme.primary;
    final metrics = appState.metricsData?.metrics;
    final burnoutRisk = appState.burnoutRisk;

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
                _buildHeader(context, appState, burnoutRisk),
                const SizedBox(height: 30),
                _buildBiometricsHub(context, metrics, primary),
                const SizedBox(height: 35),
                _buildTasksSection(context, appState, primary),
                const SizedBox(height: 35),
                _buildMentalReflection(context, primary),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppState appState,
    dynamic burnoutRisk,
  ) {
    final error = Theme.of(context).colorScheme.error;
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.get('yourVitalBalance'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.get('insightsAndTasks'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        if (burnoutRisk != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: error.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text(
                  '${burnoutRisk.riskScore.toInt()}%',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n.get('burnoutRisk'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 8,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBiometricsHub(BuildContext context, MetricsData? metrics, Color primary) {
    final error = Theme.of(context).colorScheme.error;
    final l10n = AppLocalizations.of(context);
    final sleepDuration = metrics?.sleepDuration ?? 0;
    final sleepQuality = metrics?.sleepQuality ?? 0;
    final heartRate = metrics?.heartRateFluctuations ?? 0;
    final physicalActivity = metrics?.physicalActivity ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.get('biometricState'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            letterSpacing: 1.5,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 140,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            children: [
              _buildBioCard(
                context,
                title: l10n.get('sleep'),
                value: '${sleepDuration.toStringAsFixed(1)}h',
                subtitle: '${l10n.get('sleepQuality')}: ${(sleepQuality * 10).toInt()}%',
                icon: Icons.nights_stay_outlined,
                color: sleepDuration < 6 ? error : primary,
                trendWidget: _buildMockWaveform(sleepDuration < 6 ? error : primary),
              ),
              const SizedBox(width: 15),
              _buildBioCard(
                context,
                title: l10n.get('hr'),
                value: '${heartRate.toInt()} BPM',
                subtitle: l10n.get('restingAvg'),
                icon: Icons.monitor_heart_outlined,
                color: Colors.amber.shade600,
                trendWidget: _buildMockLineChart(Colors.amber.shade600),
              ),
              const SizedBox(width: 15),
              _buildBioCard(
                context,
                title: l10n.get('activity'),
                value: '${(physicalActivity * 100).toInt()}%',
                subtitle: l10n.get('normalized'),
                icon: Icons.timer_outlined,
                color: primary,
                trendWidget: Container(
                  height: 4,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: physicalActivity.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBioCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget trendWidget,
  }) {
    return GlassCard(
      width: 160,
      height: 140,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  letterSpacing: 1.2,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const Spacer(),
          trendWidget,
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockWaveform(Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(15, (index) {
        final heights = [10.0, 15.0, 8.0, 25.0, 30.0, 15.0, 10.0, 5.0, 12.0, 20.0, 18.0, 22.0, 10.0, 8.0, 15.0];
        return Container(
          width: 3,
          height: heights[index],
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }

  Widget _buildMockLineChart(Color color) {
    return Container(
      height: 30,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: color.withValues(alpha: 0.5), width: 2),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -5,
            right: 0,
            child: Icon(Icons.trending_down, color: color, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksSection(BuildContext context, AppState appState, Color primary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasks = appState.taskItems;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.checklist, color: primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.get('tasks'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    letterSpacing: 1.5,
                    color: primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () => setState(() => _showAddTask = !_showAddTask),
              icon: Icon(
                _showAddTask ? Icons.close : Icons.add,
                color: primary,
                size: 18,
              ),
              label: Text(
                _showAddTask ? l10n.get('cancel') : l10n.get('add'),
                style: TextStyle(color: primary, fontSize: 12),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        if (_showAddTask)
          _buildAddTaskInput(context, appState, isDark, primary),

        if (tasks.isEmpty)
          _buildEmptyTasks(context, primary)
        else
          ...tasks.map((task) => _buildTaskCard(context, task, appState, primary)),
      ],
    );
  }

  Widget _buildAddTaskInput(BuildContext context, AppState appState, bool isDark, Color primary) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: primary.withValues(alpha: 0.3),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _taskController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: l10n.get('taskTitle'),
              hintStyle: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                onTap: _pickDeadline,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                      const SizedBox(width: 6),
                      Text(
                        _taskDeadline != null
                            ? DateFormat('MMM d, h:mm a').format(_taskDeadline!)
                            : l10n.get('setDeadline'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_taskDeadline != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() => _taskDeadline = null),
                  icon: Icon(Icons.close, size: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                  splashRadius: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(maxWidth: 28, maxHeight: 28),
                ),
              ],
              const Spacer(),
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  onPressed: () => _addTask(appState),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(l10n.get('addTask'), style: const TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTasks(BuildContext context, Color primary) {
    return GlassCard(
      height: 100,
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(
          AppLocalizations.of(context).get('noTasksYet'),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, TaskItem task, AppState appState, Color primary) {
    final error = Theme.of(context).colorScheme.error;

    DateTime? deadline;
    try {
      deadline = DateTime.parse(task.deadline);
    } catch (_) {}

    final isOverdue = deadline != null && deadline.isBefore(DateTime.now()) && !task.completed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                if (task.id != null) {
                  appState.toggleTaskComplete(task.id!);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                margin: const EdgeInsetsDirectional.only(top: 2, end: 16),
                decoration: BoxDecoration(
                  color: task.completed ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: task.completed
                        ? primary
                        : isOverdue
                            ? error
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    width: 2,
                  ),
                ),
                child: task.completed
                    ? Icon(Icons.check, size: 16, color: Theme.of(context).colorScheme.surface)
                    : null,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: task.completed
                          ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
                          : Theme.of(context).colorScheme.onSurface,
                      decoration: task.completed ? TextDecoration.lineThrough : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (deadline != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          color: isOverdue ? error : Colors.amber.shade600,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM d, h:mm a').format(deadline),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isOverdue ? error : Colors.amber.shade600,
                          ),
                        ),
                        if (isOverdue) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: error.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              AppLocalizations.of(context).get('overdue'),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: error,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                if (task.id != null) {
                  final l10n = AppLocalizations.of(context);
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      title: Text(
                        l10n.get('deleteTask'),
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      ),
                      content: Text(
                        '${l10n.get('delete')} "${task.title}"?',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.get('cancel'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
                        ),
                        TextButton(
                          onPressed: () {
                            appState.deleteTask(task.id!);
                            Navigator.pop(ctx);
                          },
                          child: Text(l10n.get('delete'), style: TextStyle(color: error)),
                        ),
                      ],
                    ),
                  );
                }
              },
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMentalReflection(BuildContext context, Color primary) {
    final l10n = AppLocalizations.of(context);
    return GlassCard(
      height: 180,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_outlined, color: Theme.of(context).colorScheme.onSurface, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.get('weeklyMentalReflection'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.get('mentalReflectionDesc'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              height: 1.4,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: Material(
              borderRadius: BorderRadius.circular(12),
              color: Colors.transparent,
              elevation: 4,
              shadowColor: primary.withValues(alpha: 0.3),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QuizScreen()),
                  );
                },
                child: Ink(
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        l10n.get('startQuiz'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
