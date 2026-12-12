import 'dart:math' as math;

import 'argb_color.dart';
import 'color_distance.dart';
import 'color_format.dart';
import 'screen_frame.dart';

/// Points along a line on the frame, in pixels.
class GradientRequest {
  const GradientRequest({
    required this.frame,
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    this.maxStops = 4,
    this.tolerance = 3,
  });

  final ScreenFrame frame;
  final int startX;
  final int startY;
  final int endX;
  final int endY;

  /// 2–4 (F21).
  final int maxStops;

  /// Largest ΔE allowed between a sample and the fitted gradient.
  final double tolerance;
}

class GradientStop {
  const GradientStop(this.color, this.position);

  final ArgbColor color;

  /// 0–1 along the line.
  final double position;
}

/// A fitted `LinearGradient`: [stops] in order, plus the line's direction.
class DetectedGradient {
  const DetectedGradient({
    required this.stops,
    required this.dx,
    required this.dy,
    required this.maxError,
  });

  final List<GradientStop> stops;

  /// Unit direction of the line, for `begin`/`end`.
  final double dx;
  final double dy;

  /// Worst ΔE between a sample and the fit.
  final double maxError;

  /// One color all along: not a gradient.
  bool get isSolid =>
      stops.length == 2 &&
      ColorDistance.between(stops.first.color, stops.last.color) < 2.3;

  String toFlutter() {
    final scale = math.max(dx.abs(), dy.abs());
    final x = scale == 0 ? 1.0 : dx / scale;
    final y = scale == 0 ? 0.0 : dy / scale;
    String align(double ax, double ay) =>
        'Alignment(${_fixed(ax)}, ${_fixed(ay)})';
    final colors = stops.map((s) => 'Color(0x${_argb(s.color)})').join(', ');
    final positions = stops.map((s) => _fixed(s.position)).join(', ');
    return 'const LinearGradient(\n'
        '  begin: ${align(-x, -y)},\n'
        '  end: ${align(x, y)},\n'
        '  colors: [$colors],\n'
        '  stops: [$positions],\n'
        ')';
  }

  String toCss() {
    // CSS angles: 0deg points up, clockwise.
    final degrees = (math.atan2(dx, -dy) * 180 / math.pi + 360) % 360;
    final parts = stops
        .map(
          (s) =>
              '${ColorFormatter.hex(s.color)} ${(s.position * 100).round()}%',
        )
        .join(', ');
    return 'linear-gradient(${degrees.round()}deg, $parts)';
  }

  /// Two decimals, without a `-0.00`.
  static String _fixed(double value) =>
      (value.abs() < 0.005 ? 0.0 : value).toStringAsFixed(2);

  static String _argb(ArgbColor color) =>
      color.value.toRadixString(16).padLeft(8, '0').toUpperCase();
}

/// Reads the pixels along a line and fits the fewest stops (2–4) whose
/// straight RGB blend stays within the tolerance (F21). The split is
/// Douglas–Peucker over the color curve: add a stop where the fit is worst.
abstract final class GradientDetector {
  static DetectedGradient detect(GradientRequest request) {
    final length = math.sqrt(
      math.pow(request.endX - request.startX, 2) +
          math.pow(request.endY - request.startY, 2),
    );
    final count = length.round().clamp(2, 400);
    final samples = [
      for (var i = 0; i < count; i++) _sample(request, i / (count - 1)),
    ];
    final dx = length == 0 ? 1.0 : (request.endX - request.startX) / length;
    final dy = length == 0 ? 0.0 : (request.endY - request.startY) / length;

    final cuts = <int>[0, count - 1];
    // No two stops closer than 5% of the line: a sharp peak would
    // otherwise get two near-identical stops side by side.
    final gap = math.max(2, (count * 0.05).round());
    var worst = _worst(samples, cuts, gap);
    while (cuts.length < request.maxStops && worst.$2 > request.tolerance) {
      cuts
        ..add(worst.$1)
        ..sort();
      worst = _worst(samples, cuts, gap);
    }
    return DetectedGradient(
      stops: [for (final i in cuts) GradientStop(samples[i], i / (count - 1))],
      dx: dx,
      dy: dy,
      maxError: worst.$2,
    );
  }

  /// The pixel at [t], averaged with its 3×3 neighbours to calm noise.
  static ArgbColor _sample(GradientRequest request, double t) {
    final frame = request.frame;
    final cx = (request.startX + (request.endX - request.startX) * t).round();
    final cy = (request.startY + (request.endY - request.startY) * t).round();
    var r = 0, g = 0, b = 0, n = 0;
    for (var y = cy - 1; y <= cy + 1; y++) {
      for (var x = cx - 1; x <= cx + 1; x++) {
        if (!frame.contains(x, y)) continue;
        final p = frame.pixelAt(x, y);
        r += p.red;
        g += p.green;
        b += p.blue;
        n++;
      }
    }
    if (n == 0) return const ArgbColor(0xFF000000);
    return ArgbColor.fromRgb(red: r ~/ n, green: g ~/ n, blue: b ~/ n);
  }

  /// (index, ΔE) of the sample farthest from the blend between its cuts.
  /// The worst-fitted sample at least [gap] samples from every cut.
  static (int, double) _worst(
    List<ArgbColor> samples,
    List<int> cuts,
    int gap,
  ) {
    var index = 0;
    var error = 0.0;
    for (var c = 0; c < cuts.length - 1; c++) {
      final from = cuts[c];
      final to = cuts[c + 1];
      for (var i = from + gap; i <= to - gap; i++) {
        final t = (i - from) / (to - from);
        final fitted = _mix(samples[from], samples[to], t);
        final d = ColorDistance.between(samples[i], fitted);
        if (d > error) {
          error = d;
          index = i;
        }
      }
    }
    return (index, error);
  }

  static ArgbColor _mix(ArgbColor a, ArgbColor b, double t) =>
      ArgbColor.fromRgb(
        red: (a.red + (b.red - a.red) * t).round(),
        green: (a.green + (b.green - a.green) * t).round(),
        blue: (a.blue + (b.blue - a.blue) * t).round(),
      );
}
