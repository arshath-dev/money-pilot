import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/notes_provider.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/widgets/app_dropdown_field.dart';

class AddNoteScreen extends ConsumerStatefulWidget {
  final String? noteId; // If provided, we are editing
  final String? prefilledType;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedTransactionId;
  final String? linkedPendingPaymentId;
  final String? linkedSubscriptionId;
  final String? linkedWishlistId;
  final String? linkedTravelId;
  final String? linkedAccountId;
  final String? linkedPersonName;

  const AddNoteScreen({
    super.key,
    this.noteId,
    this.prefilledType,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedTransactionId,
    this.linkedPendingPaymentId,
    this.linkedSubscriptionId,
    this.linkedWishlistId,
    this.linkedTravelId,
    this.linkedAccountId,
    this.linkedPersonName,
  });

  @override
  ConsumerState<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends ConsumerState<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  
  String _type = 'general';
  String _priority = 'medium';
  bool _pinned = false;
  bool _favorite = false;
  DateTime? _reminderAt;

  bool _isLoading = false;
  
  final List<String> _types = [
    'general', 'finance', 'business', 'client', 'project', 'idea', 'reminder', 'meeting', 'personal'
  ];
  
  final List<String> _priorities = ['low', 'medium', 'high', 'urgent'];

  @override
  void initState() {
    super.initState();
    if (widget.prefilledType != null && _types.contains(widget.prefilledType)) {
      _type = widget.prefilledType!;
    }
    
    if (widget.noteId != null) {
      // Defer reading the provider until after build, or read it now if available
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final note = ref.read(noteByIdProvider(widget.noteId!)) ??
            await ref.read(notesRepositoryProvider).getNoteById(widget.noteId!);
        if (note != null && mounted) {
          setState(() {
            _titleController.text = note.title;
            _contentController.text = note.content;
            _type = note.type;
            _priority = note.priority;
            _pinned = note.pinned;
            _favorite = note.favorite;
            _reminderAt = note.reminderAt;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _reminderAt ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (pickedDate != null) {
      if (!mounted) return;
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_reminderAt ?? DateTime.now()),
      );
      if (pickedTime != null) {
        setState(() {
          _reminderAt = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      if (widget.noteId != null) {
        // Edit mode
        final existingNote = ref.read(noteByIdProvider(widget.noteId!)) ??
            await ref.read(notesRepositoryProvider).getNoteById(widget.noteId!);
        if (existingNote == null) {
          throw Exception('Note not found');
        } else {
          final updated = existingNote.copyWith(
            title: _titleController.text,
            content: _contentController.text,
            type: _type,
            priority: _priority,
            pinned: _pinned,
            favorite: _favorite,
            reminderAt: _reminderAt,
          );
          await ref.read(notesProvider.notifier).updateNote(updated);
        }
      } else {
        // Add mode
        await ref.read(notesProvider.notifier).addNote(
          title: _titleController.text,
          content: _contentController.text,
          type: _type,
          priority: _priority,
          pinned: _pinned,
          favorite: _favorite,
          reminderAt: _reminderAt,
          linkedClientId: widget.linkedClientId,
          linkedProjectId: widget.linkedProjectId,
          linkedTransactionId: widget.linkedTransactionId,
          linkedPendingPaymentId: widget.linkedPendingPaymentId,
          linkedSubscriptionId: widget.linkedSubscriptionId,
          linkedWishlistId: widget.linkedWishlistId,
          linkedTravelId: widget.linkedTravelId,
          linkedAccountId: widget.linkedAccountId,
          linkedPersonName: widget.linkedPersonName,
        );
      }
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(widget.noteId == null ? 'New Note' : 'Edit Note', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(_favorite ? Icons.star : Icons.star_border, color: _favorite ? Colors.amber : colors.textPrimary),
            onPressed: () => setState(() => _favorite = !_favorite),
          ),
          IconButton(
            icon: Icon(_pinned ? Icons.push_pin : Icons.push_pin_outlined, color: _pinned ? colors.primary : colors.textPrimary),
            onPressed: () => setState(() => _pinned = !_pinned),
          ),
          IconButton(
            icon: Icon(Icons.check, color: colors.primary),
            onPressed: _isLoading ? null : _saveNote,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Note Title',
                hintStyle: TextStyle(color: colors.textSecondary, fontSize: 20),
                border: InputBorder.none,
              ),
              validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
            ),
            Divider(color: colors.border),
            Row(
              children: [
                Expanded(
                  child: AppDropdownField<String>(
                    value: _type,
                    dropdownColor: colors.surface,
                    isExpanded: true,
                    style: TextStyle(color: colors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Type',
                      labelStyle: TextStyle(color: colors.textSecondary),
                      border: InputBorder.none,
                    ),
                    items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => _type = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppDropdownField<String>(
                    value: _priority,
                    dropdownColor: colors.surface,
                    isExpanded: true,
                    style: TextStyle(color: colors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Priority',
                      labelStyle: TextStyle(color: colors.textSecondary),
                      border: InputBorder.none,
                    ),
                    items: _priorities.map((p) => DropdownMenuItem(value: p, child: Text(p.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => _priority = v!),
                  ),
                ),
              ],
            ),
            Divider(color: colors.border),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.alarm, color: colors.textPrimary),
              title: Text(
                _reminderAt == null ? 'Add Reminder' : DateFormat('MMM d, y, h:mm a').format(_reminderAt!),
                style: TextStyle(color: colors.textPrimary),
              ),
              trailing: _reminderAt != null 
                  ? IconButton(
                      icon: Icon(Icons.close, color: colors.textSecondary),
                      onPressed: () => setState(() => _reminderAt = null),
                    )
                  : null,
              onTap: _pickReminderDate,
            ),
            Divider(color: colors.border),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contentController,
              style: TextStyle(color: colors.textPrimary, fontSize: 16),
              maxLines: null,
              minLines: 10,
              decoration: InputDecoration(
                hintText: 'Write your note here...',
                hintStyle: TextStyle(color: colors.textSecondary),
                border: InputBorder.none,
              ),
              validator: (v) => v == null || v.isEmpty ? 'Content is required' : null,
            ),
          ],
        ),
      ),
    );
  }
}
