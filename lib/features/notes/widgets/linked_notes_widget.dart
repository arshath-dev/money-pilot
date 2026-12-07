import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/notes_provider.dart';
import '../models/note_model.dart';
import '../../../core/theme/app_colors_extension.dart';

class LinkedNotesWidget extends ConsumerWidget {
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedTransactionId;
  final String? linkedPendingPaymentId;
  final String? linkedSubscriptionId;
  final String? linkedWishlistId;
  final String? linkedTravelId;
  final String? linkedAccountId;
  final String? linkedPersonName;
  
  final String prefilledType;

  const LinkedNotesWidget({
    super.key,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedTransactionId,
    this.linkedPendingPaymentId,
    this.linkedSubscriptionId,
    this.linkedWishlistId,
    this.linkedTravelId,
    this.linkedAccountId,
    this.linkedPersonName,
    required this.prefilledType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesState = ref.watch(notesProvider);
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Linked Notes',
                style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                final queryParams = <String, String>{};
                if (prefilledType.isNotEmpty) queryParams['type'] = prefilledType;
                if (linkedClientId != null) queryParams['linkedClientId'] = linkedClientId!;
                if (linkedProjectId != null) queryParams['linkedProjectId'] = linkedProjectId!;
                if (linkedTransactionId != null) queryParams['linkedTransactionId'] = linkedTransactionId!;
                if (linkedPendingPaymentId != null) queryParams['linkedPendingPaymentId'] = linkedPendingPaymentId!;
                if (linkedSubscriptionId != null) queryParams['linkedSubscriptionId'] = linkedSubscriptionId!;
                if (linkedWishlistId != null) queryParams['linkedWishlistId'] = linkedWishlistId!;
                if (linkedTravelId != null) queryParams['linkedTravelId'] = linkedTravelId!;
                if (linkedAccountId != null) queryParams['linkedAccountId'] = linkedAccountId!;
                if (linkedPersonName != null) queryParams['linkedPersonName'] = linkedPersonName!;
                
                final queryString = Uri(queryParameters: queryParams.isEmpty ? null : queryParams).query;
                context.push('/notes/add${queryString.isNotEmpty ? '?$queryString' : ''}');
              },
              icon: Icon(Icons.add, color: colors.primary, size: 18),
              label: Text('Add Note', style: TextStyle(color: colors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        notesState.when(
          skipLoadingOnReload: true,
          data: (notes) {
            final relevantNotes = notes.where((n) =>
              (linkedClientId != null && n.linkedClientId == linkedClientId) ||
              (linkedProjectId != null && n.linkedProjectId == linkedProjectId) ||
              (linkedTransactionId != null && n.linkedTransactionId == linkedTransactionId) ||
              (linkedPendingPaymentId != null && n.linkedPendingPaymentId == linkedPendingPaymentId) ||
              (linkedSubscriptionId != null && n.linkedSubscriptionId == linkedSubscriptionId) ||
              (linkedWishlistId != null && n.linkedWishlistId == linkedWishlistId) ||
              (linkedTravelId != null && n.linkedTravelId == linkedTravelId) ||
              (linkedAccountId != null && n.linkedAccountId == linkedAccountId) ||
              (linkedPersonName != null && n.linkedPersonName == linkedPersonName)
            ).toList();

            // Sort by pinned, then by updated date
            relevantNotes.sort((a, b) {
              if (a.pinned && !b.pinned) return -1;
              if (!a.pinned && b.pinned) return 1;
              return b.updatedAt.compareTo(a.updatedAt);
            });

            if (relevantNotes.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Center(
                  child: Text('No notes linked yet.', style: TextStyle(color: colors.textSecondary)),
                ),
              );
            }

            return Column(
              children: [
                ...relevantNotes.take(3).map((note) => _buildMiniNoteCard(context, note, colors)),
                if (relevantNotes.length > 3)
                  TextButton(
                    onPressed: () => context.push('/notes'), // Ideally navigate to filtered notes, but global notes is fine
                    child: Text('View All Linked Notes', style: TextStyle(color: colors.primary)),
                  ),
              ],
            );
          },
          loading: () => Center(child: CircularProgressIndicator(color: colors.primary)),
          error: (err, _) => Center(child: Text('Could not load notes.', style: TextStyle(color: colors.expense))),
        ),
      ],
    );
  }

  Widget _buildMiniNoteCard(BuildContext context, NoteModel note, AppColorsExtension colors) {
    return Card(
      color: colors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => context.push('/notes/${note.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.pinned) Icon(Icons.push_pin, color: colors.primary, size: 14),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                note.content,
                style: TextStyle(color: colors.textSecondary, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
