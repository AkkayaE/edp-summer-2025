import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Horizontal row of selectable color swatches used by the note form.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: [
        for (var i = 0; i < NoteColors.palette.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelected(i),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: NoteColors.of(i),
                shape: BoxShape.circle,
                border: Border.all(
                  width: 3,
                  color: i == selectedIndex
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                ),
              ),
              child: i == selectedIndex
                  ? const Icon(Icons.check, size: 16, color: Colors.black54)
                  : null,
            ),
          ),
      ],
    );
  }
}
