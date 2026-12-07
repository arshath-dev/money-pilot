import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/notes_provider.dart';
import '../../../core/theme/app_colors_extension.dart';

class NoteDetailsScreen extends ConsumerWidget {
  final String noteId;

  const NoteDetailsScreen({super.key, required this.noteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final note = ref.watch(noteByIdProvider(noteId));

    if (note == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(backgroundColor: colors.surface),
        body: Center(child: Text('Note not found', style: TextStyle(color: colors.textPrimary))),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Note Details', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(note.favorite ? Icons.star : Icons.star_border, color: note.favorite ? Colors.amber : colors.textPrimary),
            onPressed: () {
              ref.read(notesProvider.notifier).updateNote(note.copyWith(favorite: !note.favorite));
            },
          ),
          IconButton(
            icon: Icon(note.pinned ? Icons.push_pin : Icons.push_pin_outlined, color: note.pinned ? colors.primary : colors.textPrimary),
            onPressed: () {
              ref.read(notesProvider.notifier).updateNote(note.copyWith(pinned: !note.pinned));
            },
          ),
          IconButton(
            icon: Icon(Icons.edit, color: colors.textPrimary),
            onPressed: () => context.push('/notes/edit/${note.id}'),
          ),
          PopupMenuButton<String>(
            color: colors.surface,
            icon: Icon(Icons.more_vert, color: colors.textPrimary),
            onSelected: (value) async {
              if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: colors.surface,
                    title: Text('Delete Note?', style: TextStyle(color: colors.textPrimary)),
                    content: Text('Are you sure you want to delete this note?', style: TextStyle(color: colors.textSecondary)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(notesProvider.notifier).deleteNote(note.id);
                  if (context.mounted) context.pop();
                }
              } else if (value == 'toggle_status') {
                final newStatus = note.status == 'done' ? 'open' : 'done';
                ref.read(notesProvider.notifier).updateNote(note.copyWith(status: newStatus));
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'toggle_status',
                child: Text(note.status == 'done' ? 'Mark as Open' : 'Mark as Done', style: TextStyle(color: colors.textPrimary)),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildBadge(note.type.toUpperCase(), Colors.blueAccent),
                const SizedBox(width: 8),
                _buildBadge(note.priority.toUpperCase(), note.priority == 'high' || note.priority == 'urgent' ? Colors.redAccent : Colors.orange),
                const SizedBox(width: 8),
                if (note.status == 'done') _buildBadge('DONE', colors.primary),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              note.title,
              style: TextStyle(color: colors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Updated: ${DateFormat('MMM d, y, h:mm a').format(note.updatedAt)}',
              style: TextStyle(color: colors.textSecondary, fontSize: 12),
            ),
            Divider(color: colors.border, height: 32),
            if (note.reminderAt != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.alarm, color: colors.textSecondary),
                    const SizedBox(width: 12),
                    Text(
                      'Reminder: ${DateFormat('MMM d, y, h:mm a').format(note.reminderAt!)}',
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              note.content,
              style: TextStyle(color: colors.textPrimary, fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
