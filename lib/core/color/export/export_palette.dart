import '../argb_color.dart';
import '../color_spaces.dart';
import '../contrast.dart';

/// The Material roles an exported color can take (F15). The rest go in a
/// theme extension as `extra1`, `extra2`…
enum ThemeRole { primary, secondary, tertiary, surface, error }

/// One color going into an export.
class ExportEntry {
  const ExportEntry({required this.color, this.share = 0, this.role});

  final ArgbColor color;

  /// Screen share (0–1) when it came from a palette; 0 otherwise.
  final double share;
  final ThemeRole? role;

  ExportEntry withRole(ThemeRole? role) =>
      ExportEntry(color: color, share: share, role: role);
}

/// What gets exported: a palette, a collection or a seed scheme.
class ExportPalette {
  const ExportPalette({required this.name, required this.entries, this.source});

  /// Roles picked automatically (F15): the lightest of the big colors is
  /// `surface`, the most saturated is `primary`, the next `secondary`.
  factory ExportPalette.withRoles({
    required String name,
    required List<ExportEntry> entries,
    String? source,
  }) =>
      ExportPalette(name: name, source: source, entries: assignRoles(entries));

  final String name;
  final String? source;
  final List<ExportEntry> entries;

  /// Light when `surface` (or else the first color) is light.
  bool get isLight {
    final surface = colorOf(ThemeRole.surface) ?? entries.firstOrNull?.color;
    return surface == null || Contrast.relativeLuminance(surface) > 0.18;
  }

  ArgbColor? colorOf(ThemeRole role) =>
      entries.where((e) => e.role == role).firstOrNull?.color;

  List<ExportEntry> get extras => [
    for (final entry in entries)
      if (entry.role == null) entry,
  ];

  /// Gives [role] to entry [index]; whoever had it loses it.
  ExportPalette assign(int index, ThemeRole? role) => ExportPalette(
    name: name,
    source: source,
    entries: [
      for (var i = 0; i < entries.length; i++)
        if (i == index)
          entries[i].withRole(role)
        else if (role != null && entries[i].role == role)
          entries[i].withRole(null)
        else
          entries[i],
    ],
  );

  static List<ExportEntry> assignRoles(List<ExportEntry> entries) {
    final out = [for (final e in entries) e.withRole(null)];
    if (out.isEmpty) return out;
    final free = {for (var i = 0; i < out.length; i++) i};

    // surface: the biggest light color, else the biggest quiet one (dark
    // or greyish). A set of only vivid colors gets no surface.
    final bySize = free.toList()
      ..sort((a, b) => out[b].share.compareTo(out[a].share));
    final light = bySize.where(
      (i) => ColorSpaces.toHsl(out[i].color).lightness > 0.8,
    );
    final quiet = bySize.where((i) => _vividness(out[i].color) < 0.25);
    final surface = light.firstOrNull ?? quiet.firstOrNull;
    if (surface != null && out.length > 1) {
      out[surface] = out[surface].withRole(ThemeRole.surface);
      free.remove(surface);
    }

    final bySaturation = free.toList()
      ..sort(
        (a, b) => _vividness(out[b].color).compareTo(_vividness(out[a].color)),
      );
    for (final (rank, role) in [
      (0, ThemeRole.primary),
      (1, ThemeRole.secondary),
      (2, ThemeRole.tertiary),
    ]) {
      if (rank < bySaturation.length) {
        final i = bySaturation[rank];
        out[i] = out[i].withRole(role);
      }
    }
    return out;
  }

  /// Saturation, discounted near black and white where it means little.
  static double _vividness(ArgbColor color) {
    final hsl = ColorSpaces.toHsl(color);
    return hsl.saturation * (1 - (2 * hsl.lightness - 1).abs());
  }
}
