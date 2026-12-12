import 'argb_color.dart';
import 'color_distance.dart';

enum DiffKind { same, changed, added, removed }

/// One row of a palette comparison: [before] and [after] are both set for
/// [DiffKind.same] and [DiffKind.changed].
class DiffEntry {
  const DiffEntry({
    required this.kind,
    this.before,
    this.after,
    this.deltaE = 0,
  });

  final DiffKind kind;
  final ArgbColor? before;
  final ArgbColor? after;
  final double deltaE;
}

/// What changed between two palettes of the same app (F34). Colors are
/// paired greedily, closest first (CIEDE2000); a pair further apart than
/// [maxChange] is not "the same color, changed" but one removed and one
/// added.
abstract final class PaletteDiff {
  static const double maxChange = 20;

  static List<DiffEntry> between(
    List<ArgbColor> before,
    List<ArgbColor> after,
  ) {
    final pairs = <(int, int, double)>[
      for (var i = 0; i < before.length; i++)
        for (var j = 0; j < after.length; j++)
          (i, j, ColorDistance.ciede2000Between(before[i], after[j])),
    ]..sort((a, b) => a.$3.compareTo(b.$3));

    final pairedBefore = <int, (int, double)>{};
    final usedAfter = <int>{};
    for (final (i, j, deltaE) in pairs) {
      if (deltaE > maxChange) break;
      if (pairedBefore.containsKey(i) || usedAfter.contains(j)) continue;
      pairedBefore[i] = (j, deltaE);
      usedAfter.add(j);
    }

    final out = <DiffEntry>[];
    for (var i = 0; i < before.length; i++) {
      final pair = pairedBefore[i];
      if (pair == null) {
        out.add(DiffEntry(kind: DiffKind.removed, before: before[i]));
        continue;
      }
      final (j, deltaE) = pair;
      out.add(
        DiffEntry(
          kind: ColorMatch.of(deltaE) == ColorMatch.same
              ? DiffKind.same
              : DiffKind.changed,
          before: before[i],
          after: after[j],
          deltaE: deltaE,
        ),
      );
    }
    for (var j = 0; j < after.length; j++) {
      if (!usedAfter.contains(j)) {
        out.add(DiffEntry(kind: DiffKind.added, after: after[j]));
      }
    }
    // Changes first: they are what the user came for.
    const order = {
      DiffKind.changed: 0,
      DiffKind.added: 1,
      DiffKind.removed: 2,
      DiffKind.same: 3,
    };
    return out..sort((a, b) => order[a.kind]!.compareTo(order[b.kind]!));
  }
}
