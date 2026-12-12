import 'dart:math' as math;

import 'argb_color.dart';
import 'color_distance.dart';
import 'color_spaces.dart';
import 'palette_swatch.dart';
import 'screen_frame.dart';

class PaletteRequest {
  const PaletteRequest({
    required this.frame,
    this.maxColors = 8,
    this.maxSide = 256,
    this.mergeDistance = 3,
  });

  final ScreenFrame frame;
  final int maxColors;

  /// The frame is downscaled to this longer side before clustering.
  final int maxSide;

  /// Clusters whose colors are closer than this ΔE are merged.
  final double mergeDistance;
}

/// Every visibly different color of a frame, not only the main ones.
class DistinctColorsRequest {
  const DistinctColorsRequest({
    required this.frame,
    this.maxColors = 64,
    this.mergeDistance = 8,
    this.minShare = 0.0003,
  });

  final ScreenFrame frame;

  /// The list stops here; the rarest colors are left out first.
  final int maxColors;

  /// Shades closer than this ΔE (anti-aliasing, gradients) are one color.
  final double mergeDistance;

  /// Colors rarer than this fraction are edge pixels, not UI colors.
  final double minShare;
}

/// Dominant colors of a frame: weighted k-means++ in Lab over the unique
/// colors. Each cluster reports its most frequent real pixel, not an average,
/// so flat UI colors come back exactly. Deterministic; safe in `Isolate.run`.
abstract final class PaletteExtractor {
  static const int _seed = 42;
  static const int _maxIterations = 20;

  static List<PaletteSwatch> extract(PaletteRequest request) {
    final counts = _countColors(request.frame.downscaled(request.maxSide));
    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) return const [];
    final colors = counts.keys.toList()..sort();
    final weights = [for (final color in colors) counts[color]!];
    final labs = [
      for (final color in colors) ColorSpaces.toLab(ArgbColor(color)),
    ];
    final assignment = colors.length <= request.maxColors
        ? List<int>.generate(colors.length, (i) => i)
        : _cluster(labs, weights, request.maxColors);
    final swatches = _summarize(colors, weights, assignment, total);
    return _merge(swatches, request.mergeDistance);
  }

  /// All distinct colors, most common first. Pixels are bucketed by their
  /// top 5 bits per channel (each bucket keeps its most frequent real color),
  /// then each bucket joins the first kept color within ΔE, else starts one.
  static List<PaletteSwatch> distinct(DistinctColorsRequest request) {
    final counts = _countColors(request.frame);
    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) return const [];
    final bucketWeight = <int, int>{};
    final bucketTop = <int, int>{};
    counts.forEach((color, count) {
      final key = (color >> 3) & 0x1F1F1F;
      bucketWeight[key] = (bucketWeight[key] ?? 0) + count;
      final top = bucketTop[key];
      if (top == null || count > counts[top]!) bucketTop[key] = color;
    });
    final buckets = bucketWeight.keys.toList()
      ..sort((a, b) {
        final byWeight = bucketWeight[b]!.compareTo(bucketWeight[a]!);
        return byWeight != 0 ? byWeight : a.compareTo(b);
      });
    final minCount = math.max(1, (total * request.minShare).ceil());
    final keptColors = <int>[];
    final keptLabs = <Lab>[];
    final keptWeights = <int>[];
    for (final key in buckets) {
      final weight = bucketWeight[key]!;
      final color = bucketTop[key]!;
      final lab = ColorSpaces.toLab(ArgbColor(color));
      final near = _nearestWithin(lab, keptLabs, request.mergeDistance);
      if (near != -1) {
        keptWeights[near] += weight;
      } else if (weight >= minCount && keptColors.length < request.maxColors) {
        keptColors.add(color);
        keptLabs.add(lab);
        keptWeights.add(weight);
      }
    }
    return [
      for (var i = 0; i < keptColors.length; i++)
        PaletteSwatch(
          color: ArgbColor(keptColors[i]),
          share: keptWeights[i] / total,
        ),
    ]..sort(_byShareDescending);
  }

  static int _nearestWithin(Lab lab, List<Lab> kept, double gap) {
    var best = -1;
    var bestDistance = gap;
    for (var i = 0; i < kept.length; i++) {
      final distance = ColorDistance.cie76(lab, kept[i]);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i;
      }
    }
    return best;
  }

  static Map<int, int> _countColors(ScreenFrame frame) {
    final counts = <int, int>{};
    final bytes = frame.rgba;
    for (var offset = 0; offset < bytes.length; offset += 4) {
      // Letterbox around a gallery photo (F27); captures are opaque.
      if (bytes[offset + 3] == 0) continue;
      final color =
          0xFF000000 |
          (bytes[offset] << 16) |
          (bytes[offset + 1] << 8) |
          bytes[offset + 2];
      counts[color] = (counts[color] ?? 0) + 1;
    }
    return counts;
  }

  static List<int> _cluster(List<Lab> labs, List<int> weights, int k) {
    var centers = _seedCenters(labs, weights, k);
    var assignment = List<int>.filled(labs.length, 0);
    for (var iteration = 0; iteration < _maxIterations; iteration++) {
      final next = [for (final lab in labs) _nearest(lab, centers)];
      final changed = !_sameAssignment(next, assignment);
      assignment = next;
      centers = _recenter(labs, weights, assignment, centers);
      if (!changed) break;
    }
    return assignment;
  }

  /// k-means++: each next center is drawn with probability ∝ weight × D².
  static List<Lab> _seedCenters(List<Lab> labs, List<int> weights, int k) {
    final random = math.Random(_seed);
    final heaviest = weights.indexOf(weights.reduce(math.max));
    final centers = [labs[heaviest]];
    final distances = [
      for (final lab in labs) _squared(ColorDistance.cie76(lab, centers.first)),
    ];
    while (centers.length < k) {
      final scores = [
        for (var i = 0; i < labs.length; i++) weights[i] * distances[i],
      ];
      final total = scores.fold<double>(0, (sum, score) => sum + score);
      if (total == 0) break;
      var target = random.nextDouble() * total;
      var picked = 0;
      while (picked < scores.length - 1 && target >= scores[picked]) {
        target -= scores[picked];
        picked++;
      }
      centers.add(labs[picked]);
      for (var i = 0; i < labs.length; i++) {
        final distance = _squared(ColorDistance.cie76(labs[i], labs[picked]));
        if (distance < distances[i]) distances[i] = distance;
      }
    }
    return centers;
  }

  static int _nearest(Lab lab, List<Lab> centers) {
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < centers.length; i++) {
      final distance = ColorDistance.cie76(lab, centers[i]);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = i;
      }
    }
    return best;
  }

  static List<Lab> _recenter(
    List<Lab> labs,
    List<int> weights,
    List<int> assignment,
    List<Lab> previous,
  ) {
    final sums = List.generate(previous.length, (_) => [0.0, 0.0, 0.0, 0.0]);
    for (var i = 0; i < labs.length; i++) {
      final sum = sums[assignment[i]];
      sum[0] += labs[i].l * weights[i];
      sum[1] += labs[i].a * weights[i];
      sum[2] += labs[i].b * weights[i];
      sum[3] += weights[i];
    }
    return [
      for (var c = 0; c < previous.length; c++)
        sums[c][3] == 0
            ? previous[c]
            : Lab(
                sums[c][0] / sums[c][3],
                sums[c][1] / sums[c][3],
                sums[c][2] / sums[c][3],
              ),
    ];
  }

  /// One swatch per cluster: its most frequent color and its total share.
  static List<PaletteSwatch> _summarize(
    List<int> colors,
    List<int> weights,
    List<int> assignment,
    int total,
  ) {
    final clusterWeight = <int, int>{};
    final topColor = <int, int>{};
    for (var i = 0; i < colors.length; i++) {
      final cluster = assignment[i];
      clusterWeight[cluster] = (clusterWeight[cluster] ?? 0) + weights[i];
      final top = topColor[cluster];
      if (top == null || weights[i] > weights[top]) topColor[cluster] = i;
    }
    return [
      for (final cluster in clusterWeight.keys)
        PaletteSwatch(
          color: ArgbColor(colors[topColor[cluster]!]),
          share: clusterWeight[cluster]! / total,
        ),
    ]..sort(_byShareDescending);
  }

  static List<PaletteSwatch> _merge(List<PaletteSwatch> swatches, double gap) {
    final kept = <PaletteSwatch>[];
    for (final swatch in swatches) {
      final index = kept.indexWhere(
        (k) => ColorDistance.between(k.color, swatch.color) < gap,
      );
      if (index == -1) {
        kept.add(swatch);
      } else {
        final into = kept[index];
        kept[index] = PaletteSwatch(
          color: into.color,
          share: into.share + swatch.share,
        );
      }
    }
    return kept..sort(_byShareDescending);
  }

  static int _byShareDescending(PaletteSwatch a, PaletteSwatch b) {
    final byShare = b.share.compareTo(a.share);
    return byShare != 0 ? byShare : a.color.value.compareTo(b.color.value);
  }

  static bool _sameAssignment(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static double _squared(double value) => value * value;
}
