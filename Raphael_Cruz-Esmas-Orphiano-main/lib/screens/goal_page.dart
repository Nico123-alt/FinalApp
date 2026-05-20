import 'package:flutter/material.dart';

import '../models/goal_model.dart';
import '../services/goal_service.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  static const Color _accentColor = Color(0xFF35E8AE);

  final GoalService _goalService = GoalService();

  Future<void> _saveGoal({
    GoalModel? goal,
    required String title,
    required String timeframe,
  }) async {
    await _goalService.saveGoal(
      goalId: goal?.id,
      title: title,
      timeframe: timeframe,
    );
  }

  Future<void> _deleteGoal(GoalModel goal) async {
    await _goalService.deleteGoal(goal.id);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Goal deleted')));
  }

  Future<void> _toggleGoalCompletion(GoalModel goal, bool? completed) async {
    if (completed == null) return;
    await _goalService.toggleGoalCompletion(goal.id, completed);
  }

  void _showGoalDialog({GoalModel? goal}) {
    final titleController = TextEditingController(text: goal?.title ?? '');
    final timeframeController = TextEditingController(
      text: goal?.timeframe ?? '',
    );
    final isEditing = goal != null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Edit Goal' : 'Add Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Goal',
                  hintText: 'Enter your goal',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeframeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Timeframe',
                  hintText: 'Daily, weekly, or a target date',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final timeframe = timeframeController.text.trim();

                if (title.isEmpty) return;

                try {
                  await _saveGoal(
                    goal: goal,
                    title: title,
                    timeframe: timeframe.isEmpty ? 'Anytime' : timeframe,
                  );

                  if (context.mounted) Navigator.pop(context);
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Unable to save goal: $error'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
              child: Text(isEditing ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      timeframeController.dispose();
    });
  }

  Future<void> _confirmDelete(GoalModel goal) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Goal'),
          content: Text('Delete "${goal.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _deleteGoal(goal);
    }
  }

  Widget _buildGoalRow(GoalModel goal) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final mutedColor = isDark ? Colors.white54 : Colors.black54;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: goal.completed
            ? Colors.transparent
            : isDark
            ? const Color(0xFF242424)
            : const Color(0xFFF2F5F4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        minLeadingWidth: 28,
        contentPadding: const EdgeInsets.only(left: 8, right: 4),
        leading: Transform.scale(
          scale: 1.05,
          child: Checkbox(
            value: goal.completed,
            shape: const CircleBorder(),
            side: BorderSide(
              color: goal.completed ? _accentColor : mutedColor,
              width: 2,
            ),
            activeColor: _accentColor,
            checkColor: isDark ? Colors.black : Colors.white,
            onChanged: (value) => _toggleGoalCompletion(goal, value),
          ),
        ),
        title: Text(
          goal.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: goal.completed ? mutedColor : textColor,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            decoration: goal.completed ? TextDecoration.lineThrough : null,
            decorationColor: mutedColor,
          ),
        ),
        subtitle: goal.timeframe == 'Anytime'
            ? null
            : Text(
                goal.timeframe,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_horiz_rounded, color: mutedColor),
          tooltip: 'Goal actions',
          onSelected: (value) {
            if (value == 'edit') {
              _showGoalDialog(goal: goal);
            } else if (value == 'delete') {
              _confirmDelete(goal);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklist(List<GoalModel> goals) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completedCount = goals.where((goal) => goal.completed).length;
    final totalCount = goals.length;
    final remainingCount = totalCount - completedCount;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF050606) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? const Color(0xFF222323) : const Color(0xFFE1E7E5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: _accentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Daily Checklist',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '$completedCount/$totalCount completed',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: _accentColor,
                  backgroundColor: isDark
                      ? const Color(0xFF252525)
                      : const Color(0xFFE4EBE8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                remainingCount == 1
                    ? '1 goal left to do'
                    : '$remainingCount goals left to do',
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              if (goals.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(
                    child: Text(
                      'No goals yet. Add one to get started.',
                      style: TextStyle(
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                    ),
                  ),
                )
              else
                ...goals.map(_buildGoalRow),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Row(
          children: [
            Icon(Icons.track_changes_rounded, size: 19),
            SizedBox(width: 8),
            Text(
              'Active Goals',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...goals.where((goal) => !goal.completed).map(_buildActiveGoalCard),
      ],
    );
  }

  Widget _buildActiveGoalCard(GoalModel goal) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF050606) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF222323) : const Color(0xFFE1E7E5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  goal.timeframe,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit goal',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => _showGoalDialog(goal: goal),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF6FAF8),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showGoalDialog(),
        backgroundColor: isDark ? Colors.white : _accentColor,
        foregroundColor: isDark ? Colors.black : Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Goals',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                'Track your progress',
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 26),
              StreamBuilder<List<GoalModel>>(
                stream: _goalService.watchGoals(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Unable to load goals: ${snapshot.error}'),
                    );
                  }

                  return _buildChecklist(snapshot.data ?? const []);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
