part of 'theme_diff_cubit.dart';

enum ThemeDiffStatus { loading, ready, missing }

class ThemeDiffState {
  const ThemeDiffState({
    this.status = ThemeDiffStatus.loading,
    this.source,
    this.otherId,
  });

  final ThemeDiffStatus status;
  final ThemeDiffSource? source;

  /// The palette compared against; the newest other one by default.
  final int? otherId;

  SavedPalette? get other {
    final others = source?.others ?? const <SavedPalette>[];
    return others.where((p) => p.id == otherId).firstOrNull;
  }

  /// Older one first: the diff reads "before → after".
  (SavedPalette, SavedPalette)? get ordered {
    final base = source?.palette;
    final other = this.other;
    if (base == null || other == null) return null;
    return other.createdAt.isBefore(base.createdAt)
        ? (other, base)
        : (base, other);
  }

  List<DiffEntry> get entries {
    final pair = ordered;
    if (pair == null) return const [];
    final (before, after) = pair;
    return PaletteDiff.between(
      [for (final s in before.swatches) s.color],
      [for (final s in after.swatches) s.color],
    );
  }

  int countOf(DiffKind kind) => entries.where((e) => e.kind == kind).length;

  static String kindKey(DiffKind kind) => switch (kind) {
    DiffKind.changed => LocaleKeys.diffChanged,
    DiffKind.added => LocaleKeys.diffAdded,
    DiffKind.removed => LocaleKeys.diffRemoved,
    DiffKind.same => LocaleKeys.diffSame,
  };

  ThemeDiffState copyWith({
    ThemeDiffStatus? status,
    ThemeDiffSource? source,
    int? otherId,
  }) {
    return ThemeDiffState(
      status: status ?? this.status,
      source: source ?? this.source,
      otherId: otherId ?? this.otherId,
    );
  }
}
