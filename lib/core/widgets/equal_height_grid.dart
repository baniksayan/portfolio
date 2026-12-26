import 'package:flutter/material.dart';

/// Arranges cards into equal-height rows using balanced row counts so no grid
/// leaves an awkward single-card orphan row (for example 7 items in 3 cols
/// becomes `2 + 2 + 3`, and 10 items in 3 cols becomes `3 + 3 + 2 + 2`).
///
/// NOTE: Child widgets inside [EqualHeightGrid] must NOT contain a
/// `LayoutBuilder` because each row uses `IntrinsicHeight`.
class EqualHeightGrid extends StatelessWidget {
  const EqualHeightGrid({
    super.key,
    required this.children,
    required this.maxColumns,
    this.spacing = 20,
    this.runSpacing = 20,
    this.balanceOrphans = true,
  });

  final List<Widget> children;
  final int maxColumns;
  final double spacing;
  final double runSpacing;
  final bool balanceOrphans;

  /// Computes balanced column counts per row avoiding a lone orphan card when
  /// [balanceOrphans] is true and `maxColumns >= 2`.
  static List<int> rowSizes(int total, int maxCols, {bool balance = true}) {
    if (total <= 0) return const <int>[];
    final int safeCols = maxCols < 1 ? 1 : maxCols;
    if (safeCols == 1 || total <= safeCols) return <int>[total];

    final List<int> sizes = <int>[];
    int remaining = total;
    while (remaining > 0) {
      if (remaining <= safeCols) {
        sizes.add(remaining);
        break;
      }
      if (balance && remaining % safeCols == 1 && safeCols >= 3) {
        // Split trailing (maxCols + 1) across two balanced rows (e.g. 4 -> 2 + 2).
        if (remaining == safeCols + 1) {
          final int first = (remaining / 2).ceil();
          sizes.add(first);
          sizes.add(remaining - first);
          break;
        }
      }
      sizes.add(safeCols);
      remaining -= safeCols;
    }

    // For 7 items with maxCols=3, `3 + 2 + 2` is balanced and orphan-free!
    return sizes;
  }

  @override
  Widget build(BuildContext context) {
    final List<int> sizes = rowSizes(
      children.length,
      maxColumns,
      balance: balanceOrphans,
    );

    if (maxColumns <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            FocusTraversalGroup(child: children[i]),
            if (i < children.length - 1) SizedBox(height: runSpacing),
          ],
        ],
      );
    }

    final List<Widget> rows = <Widget>[];
    int cursor = 0;

    for (int r = 0; r < sizes.length; r++) {
      final int count = sizes[r];
      final List<Widget> rowItems = children.sublist(cursor, cursor + count);
      cursor += count;

      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < rowItems.length; i++) ...[
                Expanded(
                  child: FocusTraversalGroup(
                    child: rowItems[i],
                  ),
                ),
                if (i < rowItems.length - 1) SizedBox(width: spacing),
              ],
            ],
          ),
        ),
      );
      if (r < sizes.length - 1) {
        rows.add(SizedBox(height: runSpacing));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
