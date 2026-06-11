import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db/app_database.dart';
import '../theme/app_theme.dart';

/// Custom UI component: a note card with a "folded paper corner" drawn with
/// [CustomPaint], a colored accent stripe and hover feedback for desktop.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = NoteColors.of(note.colorIndex);
    final dateText = DateFormat.yMMMd().add_Hm().format(note.updatedAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: _FoldedCornerPainter(
            accent: accent,
            shadow: scheme.shadow.withValues(alpha: 0.25),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: note.isPinned ? 'Unpin' : 'Pin',
                      icon: Icon(
                        note.isPinned
                            ? Icons.push_pin
                            : Icons.push_pin_outlined,
                        size: 18,
                      ),
                      onPressed: onTogglePin,
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: onDelete,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    note.content,
                    overflow: TextOverflow.fade,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dateText,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.outline,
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

/// Paints a folded-paper corner in the top-right of the card using the
/// note's accent color.
class _FoldedCornerPainter extends CustomPainter {
  const _FoldedCornerPainter({required this.accent, required this.shadow});

  final Color accent;
  final Color shadow;

  static const double _fold = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final foldPath = Path()
      ..moveTo(size.width - _fold, 0)
      ..lineTo(size.width, _fold)
      ..lineTo(size.width - _fold, _fold)
      ..close();

    canvas.drawPath(
      foldPath.shift(const Offset(-1, 1)),
      Paint()..color = shadow,
    );
    canvas.drawPath(foldPath, Paint()..color = accent);

    // The "cut away" triangle above the fold.
    final cutPath = Path()
      ..moveTo(size.width - _fold, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, _fold)
      ..close();
    canvas.drawPath(cutPath, Paint()..color = accent.withValues(alpha: 0.25));
  }

  @override
  bool shouldRepaint(_FoldedCornerPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.shadow != shadow;
}
