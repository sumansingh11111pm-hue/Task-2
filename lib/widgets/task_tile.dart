import 'package:flutter/material.dart';
import '../models/task_model.dart';

const _primary = Color(0xFF6558F5);
const _ink = Color(0xFF20223A);

class TaskTile extends StatelessWidget {
  final TodoTask task;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final completed = task.isCompleted;
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: completed ? const Color(0xFFDDF3E6) : const Color(0xFFEBECF4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF25264A).withValues(alpha: .035),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 5, 8),
        child: Row(
          children: [
            Checkbox(
              value: completed,
              onChanged: onToggle,
              activeColor: _primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              side: const BorderSide(color: Color(0xFFC8CADB), width: 1.5),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: InkWell(
                onTap: () => onToggle(!completed),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          color: completed ? const Color(0xFF989AAF) : _ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: completed
                                  ? const Color(0xFF2DA66D)
                                  : const Color(0xFFF0A23B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            completed ? 'Completed' : 'In progress',
                            style: TextStyle(
                              color: completed
                                  ? const Color(0xFF27935F)
                                  : const Color(0xFFB77A1E),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Task options',
              icon: const Icon(
                Icons.more_horiz_rounded,
                color: Color(0xFF8588A3),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 19, color: _primary),
                      SizedBox(width: 10),
                      Text('Edit task'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: Color(0xFFE34D59),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Delete task',
                        style: TextStyle(color: Color(0xFFE34D59)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
