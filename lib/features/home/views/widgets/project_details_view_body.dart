import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/cache/cache_data.dart';
import '../../cubit/tasks/tasks_cubit.dart';
import '../../data/model/project_model.dart';
import '../../data/model/task_model.dart';

class ProjectDetailsViewBody extends StatelessWidget {
  final ProjectModel project;
  const ProjectDetailsViewBody({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              color: const Color(0xFF6487E3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text('Back', style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 14)),
                          ],
                        ),
                      ),
                      Icon(Icons.more_horiz, color: Colors.white.withOpacity(0.85), size: 22),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    project.title ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  if (project.description != null && project.description!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      project.description!,
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<TasksCubit, TasksState>(
                listener: (context, state) {
                  if (state is TasksFailureState) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.error), backgroundColor: Colors.redAccent),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is TasksLoadingState) {
                    return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF6487E3)),
                    );
                  }
                  if (state is TasksSuccessState) {
                    return _TasksBody(project: project, tasks: state.tasks);
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6487E3),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showAddTaskSheet(context),
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    final cubit = context.read<TasksCubit>();
    final titleCtrl = TextEditingController();
    String priority = 'medium';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add task', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Task title',
                  filled: true,
                  fillColor: const Color(0xFFF5F7FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Priority', style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 8),
              Row(
                children: ['low', 'medium', 'high'].map((p) {
                  final selected = priority == p;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => priority = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFF6487E3) : const Color(0xFFE8EDFB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          p[0].toUpperCase() + p.substring(1),
                          style: TextStyle(
                            fontSize: 12,
                            color: selected ? Colors.white : const Color(0xFF4466C4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6487E3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final userId = CacheData.userId;
                    if (userId == null || userId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Your session expired, please log in again.')),
                      );
                      Navigator.pop(ctx);
                      return;
                    }
                    cubit.createTask(
                      projectId: project.id!,
                      userId: userId,
                      title: titleCtrl.text.trim(),
                      priority: priority,
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add task', style: TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TasksBody extends StatelessWidget {
  final ProjectModel project;
  final List<TaskModel> tasks;
  const _TasksBody({required this.project, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((t) => t.isDone).length;
    final inProgress = tasks.where((t) => t.isInProgress).length;
    final pending = tasks.where((t) => t.isPending).length;
    final total = tasks.length;

    return RefreshIndicator(
      color: const Color(0xFF6487E3),
      onRefresh: () async =>
          context.read<TasksCubit>().getTasks(projectId: project.id!),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.2,
              children: [
                _StatCard(num: '$total', label: 'Total tasks'),
                _StatCard(num: '$done', label: 'Done'),
                _StatCard(num: '$inProgress', label: 'In progress'),
                _StatCard(num: '$pending', label: 'Pending'),
              ],
            ),
            const SizedBox(height: 12),
            // Tasks list
            const Text('Tasks', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            if (tasks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No tasks yet. Tap + to add one.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ...tasks.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TaskCard(projectId: project.id!, task: task),
              )),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String num;
  final String label;
  const _StatCard({required this.num, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDFC), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(num, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Color(0xFF6487E3))),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final String projectId;
  final TaskModel task;
  const _TaskCard({required this.projectId, required this.task});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8EDFC), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (!task.isDone) {
                context.read<TasksCubit>().markTaskDone(projectId: projectId, taskId: task.id!);
              }
            },
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.isDone ? const Color(0xFF6487E3) : Colors.transparent,
                border: Border.all(
                  color: const Color(0xFF6487E3),
                  width: 1.5,
                ),
              ),
              child: task.isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: task.isDone ? Colors.grey : const Color(0xFF1A1A2E),
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    _PriorityBadge(priority: task.priority ?? 'medium'),
                    if (task.dueDate != null) ...[
                      const SizedBox(width: 6),
                      Text(task.dueDate!, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    Color bg; Color fg;
    switch (priority) {
      case 'high':
        bg = const Color(0xFFFCEBEB); fg = const Color(0xFFA32D2D);
        break;
      case 'low':
        bg = const Color(0xFFE6F3DE); fg = const Color(0xFF3B6D11);
        break;
      default:
        bg = const Color(0xFFE8EDFB); fg = const Color(0xFF4466C4);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        priority[0].toUpperCase() + priority.substring(1),
        style: TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.w500),
      ),
    );
  }
}