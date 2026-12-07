import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/notes_provider.dart';
import '../models/note_model.dart';
import '../../../core/theme/app_colors_extension.dart';

class NotesScreen extends ConsumerStatefulWidget {
  final Map<String, String> queryParams;
  
  const NotesScreen({super.key, this.queryParams = const {}});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All';

  late final bool _isBusinessMode;
  
  final List<String> _filters = [
    'All', 'Pinned', 'Reminders', 'Personal', 'Finance', 'Business', 'Ideas', 'Done'
  ];

  @override
  void initState() {
    super.initState();
    _isBusinessMode = widget.queryParams['type'] == 'business';
  }

  void _safeBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/more');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Text(
          _isBusinessMode ? 'Business Notes' : 'Global Notes',
          style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: colors.textPrimary),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _safeBack,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final queryStr = Uri(queryParameters: widget.queryParams).query;
          context.push('/notes/add?$queryStr');
        },
        backgroundColor: colors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildSearchBar(colors),
            ),
            if (!_isBusinessMode)
              SliverToBoxAdapter(
                child: _buildFilterChips(colors),
              ),
            notesAsync.when(
              skipLoadingOnReload: true,
              data: (notes) {
                final filteredNotes = _filterNotes(notes);
                if (filteredNotes.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(colors),
                  );
                }

                final pinned = filteredNotes.where((n) => n.pinned).toList();
                final reminders = filteredNotes.where((n) => !n.pinned && n.reminderAt != null).toList();
                final others = filteredNotes.where((n) => !n.pinned && n.reminderAt == null).toList();

                return SliverList(
                  delegate: SliverChildListDelegate([
                    if (pinned.isNotEmpty) ...[
                      _buildSectionHeader('Pinned', colors),
                      ...pinned.map((n) => _buildNoteCard(n, colors)),
                    ],
                    if (reminders.isNotEmpty) ...[
                      _buildSectionHeader('Reminders', colors),
                      ...reminders.map((n) => _buildNoteCard(n, colors)),
                    ],
                    if (others.isNotEmpty) ...[
                      if (pinned.isNotEmpty || reminders.isNotEmpty)
                        _buildSectionHeader('All Notes', colors),
                      ...others.map((n) => _buildNoteCard(n, colors)),
                    ],
                    const SizedBox(height: 80), // FAB padding
                  ]),
                );
              },
              loading: () => SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: colors.primary)),
              ),
              error: (err, stack) => SliverFillRemaining(
                child: Center(
                  child: Text('Error loading notes: $err', style: const TextStyle(color: Colors.red)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSearchBar(AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        style: TextStyle(color: colors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search notes...',
          hintStyle: TextStyle(color: colors.textSecondary),
          prefixIcon: Icon(Icons.search, color: colors.textSecondary),
          filled: true,
          fillColor: colors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(AppColorsExtension colors) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedFilter = filter);
              },
              backgroundColor: colors.surface,
              selectedColor: colors.primary,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : colors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? colors.primary : colors.border,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(AppColorsExtension colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notes, size: 64, color: colors.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            'No notes found',
            style: TextStyle(color: colors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(NoteModel note, AppColorsExtension colors) {
    return Card(
      color: colors.surface,
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      elevation: 0,
      child: InkWell(
        onTap: () => context.push('/notes/${note.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      note.title.isNotEmpty ? note.title : 'Untitled',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.pinned) Icon(Icons.push_pin, color: colors.primary, size: 16),
                  if (note.favorite) const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(Icons.star, color: Colors.amber, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.content.isNotEmpty ? note.content : 'No content',
                style: TextStyle(color: colors.textSecondary, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildBadge(note.type, Colors.blueAccent),
                  if (note.priority == 'high' || note.priority == 'urgent')
                    _buildBadge(note.priority.toUpperCase(), Colors.red),
                  if (note.reminderAt != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.alarm, color: colors.textSecondary, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MMM d').format(note.reminderAt!),
                          style: TextStyle(color: colors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  List<NoteModel> _filterNotes(List<NoteModel> notes) {
    var filtered = notes.toList();

    if (_isBusinessMode) {
      filtered = filtered.where((n) => 
        n.type == 'business' || 
        n.type == 'client' || 
        n.type == 'project' || 
        n.linkedClientId != null || 
        n.linkedProjectId != null
      ).toList();
    } else {
      if (widget.queryParams.containsKey('linkedClientId')) {
        filtered = filtered.where((n) => n.linkedClientId == widget.queryParams['linkedClientId']).toList();
      }
      if (widget.queryParams.containsKey('linkedProjectId')) {
        filtered = filtered.where((n) => n.linkedProjectId == widget.queryParams['linkedProjectId']).toList();
      }
      if (widget.queryParams.containsKey('linkedTransactionId')) {
        filtered = filtered.where((n) => n.linkedTransactionId == widget.queryParams['linkedTransactionId']).toList();
      }
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((n) => 
        n.title.toLowerCase().contains(q) || n.content.toLowerCase().contains(q)
      ).toList();
    }

    if (!_isBusinessMode) {
      switch (_selectedFilter) {
        case 'Pinned':
          filtered = filtered.where((n) => n.pinned).toList();
          break;
        case 'Reminders':
          filtered = filtered.where((n) => n.reminderAt != null).toList();
          break;
        case 'Business':
          filtered = filtered.where((n) => n.type == 'business').toList();
          break;
        case 'Finance':
          filtered = filtered.where((n) => n.type == 'finance').toList();
          break;
        case 'Personal':
          filtered = filtered.where((n) => n.type == 'personal').toList();
          break;
        case 'Ideas':
          filtered = filtered.where((n) => n.type == 'idea').toList();
          break;
        case 'Done':
          filtered = filtered.where((n) => n.status == 'done').toList();
          break;
        case 'All':
        default:
          if (_searchQuery.isEmpty) {
            filtered = filtered.where((n) => n.status != 'done').toList();
          }
          break;
      }
    } else {
      if (_searchQuery.isEmpty) {
        filtered = filtered.where((n) => n.status != 'done').toList();
      }
    }

    filtered.sort((a, b) {
      if (a.pinned && !b.pinned) return -1;
      if (!a.pinned && b.pinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }
}
