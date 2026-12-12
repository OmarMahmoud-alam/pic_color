/// A `major.minor.patch` version. Build numbers (`+12`) and pre-release tags
/// (`-beta`) are ignored; missing or non-numeric parts read as `0`.
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.parts);

  factory AppVersion.parse(String raw) {
    final core = raw.trim().split(RegExp('[+-]')).first;
    return AppVersion(
      core.split('.').map((part) => int.tryParse(part) ?? 0).toList(),
    );
  }

  final List<int> parts;

  @override
  int compareTo(AppVersion other) {
    final length = parts.length > other.parts.length
        ? parts.length
        : other.parts.length;
    for (var i = 0; i < length; i++) {
      final diff = _at(i) - other._at(i);
      if (diff != 0) return diff.sign;
    }
    return 0;
  }

  bool operator >(AppVersion other) => compareTo(other) > 0;

  int _at(int index) => index < parts.length ? parts[index] : 0;
}
