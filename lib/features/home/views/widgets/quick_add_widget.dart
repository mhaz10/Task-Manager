import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/cache/cache_data.dart';
import 'package:task_manager/features/home/cubit/projects/projects_cubit.dart';

// ─── Data model ───────────────────────────────────────────────────────────────
// IMPORTANT: these values are sent as-is to Supabase's `status` column, which
// has a CHECK constraint allowing only 'active' | 'completed' | 'archived'.
// Keep this enum in sync with the backend schema.
enum ProjectStatus { active, archived, completed }

extension ProjectStatusExt on ProjectStatus {
  String get label {
    switch (this) {
      case ProjectStatus.active:    return 'Active';
      case ProjectStatus.archived:  return 'Archived';
      case ProjectStatus.completed: return 'Completed';
    }
  }

  Color get color {
    switch (this) {
      case ProjectStatus.active:    return const Color(0xFF6487E3);
      case ProjectStatus.archived:  return const Color(0xFFF59E0B);
      case ProjectStatus.completed: return const Color(0xFF22C55E);
    }
  }

  IconData get icon {
    switch (this) {
      case ProjectStatus.active:    return Icons.rocket_launch_rounded;
      case ProjectStatus.archived:  return Icons.archive_rounded;
      case ProjectStatus.completed: return Icons.check_circle_rounded;
    }
  }
}

// ─── Dialog ───────────────────────────────────────────────────────────────────
Future<void> showCreateProjectDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.45),
    builder: (_) {
      return BlocProvider.value(
        value: context.read<ProjectsCubit>(),
        child: const _CreateProjectDialog(),
      );
    },
  );
}

class _CreateProjectDialog extends StatefulWidget {
  const _CreateProjectDialog();

  @override
  State<_CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<_CreateProjectDialog>
    with SingleTickerProviderStateMixin {

  final _titleCtrl       = TextEditingController();
  final _descCtrl        = TextEditingController();
  ProjectStatus _status  = ProjectStatus.active;
  late AnimationController _animCtrl;
  late Animation<double>   _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty) return;
    final userId = CacheData.userId;
    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your session expired, please log in again.')),
      );
      Navigator.of(context).pop();
      return;
    }
    ProjectsCubit.get(context).createProject(
      userId: userId,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      status: _status.name,
    );
    // Close the dialog right away; the home screen's BlocBuilder will pick
    // up the loading/success/error states and refresh the project list.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6487E3).withOpacity(0.18),
                blurRadius: 40,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Header ──────────────────────────────────────
                _DialogHeader(status: _status),
            
                // ── Form ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel(label: 'Project Title'),
                      const SizedBox(height: 6),
                      _StyledTextField(
                        controller: _titleCtrl,
                        hint: 'e.g. Redesign Landing Page',
                        maxLines: 1,
                      ),
            
                      const SizedBox(height: 16),
                      _FieldLabel(label: 'Description'),
                      const SizedBox(height: 6),
                      _StyledTextField(
                        controller: _descCtrl,
                        hint: 'What is this project about?',
                        maxLines: 3,
                      ),
            
                      const SizedBox(height: 20),
                      _FieldLabel(label: 'Status'),
                      const SizedBox(height: 10),
                      _StatusSelector(
                        selected: _status,
                        onChanged: (s) => setState(() => _status = s),
                      ),
                    ],
                  ),
                ),
            
                // ── Actions ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Cancel
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F4FD),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: Color(0xFF6487E3),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Create
                      Expanded(
                        child: GestureDetector(
                          onTap: _submit,
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7C9EF0), Color(0xFF6487E3)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6487E3).withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Create Project',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Header widget ────────────────────────────────────────────────────────────
class _DialogHeader extends StatelessWidget {
  final ProjectStatus status;
  const _DialogHeader({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7C9EF0),
            status.color.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.folder_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New Project',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Fill in the details below',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Field label ──────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF374151),
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
  }
}

// ─── Styled text field ────────────────────────────────────────────────────────
class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _StyledTextField({
    required this.controller,
    required this.hint,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        filled: true,
        fillColor: const Color(0xFFF8FAFF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8EDF8), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6487E3), width: 1.5),
        ),
      ),
    );
  }
}

// ─── Status selector ──────────────────────────────────────────────────────────
class _StatusSelector extends StatelessWidget {
  final ProjectStatus selected;
  final ValueChanged<ProjectStatus> onChanged;
  const _StatusSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: ProjectStatus.values.map((s) {
        final isSelected = s == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: s != ProjectStatus.completed ? 8 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? s.color.withOpacity(0.1) : const Color(0xFFF8FAFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? s.color : const Color(0xFFE8EDF8),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(s.icon, size: 18, color: isSelected ? s.color : Colors.grey.shade400),
                  const SizedBox(height: 4),
                  Text(
                    s.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? s.color : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Quick Add Card (unchanged public API) ────────────────────────────────────
class QuickAddCard extends StatelessWidget {
  const QuickAddCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF6487E3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New project?',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                'Start organising your tasks',
                style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => showCreateProjectDialog(context),  // ← hooked up
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.4), width: 0.5),
              ),
              child: const Text(
                '+ Create',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}