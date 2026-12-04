class StatusLabels {
  static List<String> parse(String? value) {
    final labels = <String>[];
    final seen = <String>{};
    for (final part in (value ?? '').split(';')) {
      final label = part.trim();
      if (label.isNotEmpty && seen.add(label.toLowerCase())) labels.add(label);
    }
    return labels;
  }

  static String? normalize(String? value) {
    final labels = parse(value);
    if (labels.length > 20 || labels.any((label) => label.length > 100))
      throw const FormatException(
        'Use up to 20 labels, each at most 100 characters.',
      );
    return labels.isEmpty ? null : labels.join('; ');
  }

  static String toggle(String? value, String label) {
    final labels = parse(value);
    if (labels.any((s) => s.toLowerCase() == label.toLowerCase())) {
      labels.removeWhere((s) => s.toLowerCase() == label.toLowerCase());
    } else {
      labels.add(label);
    }
    return labels.join('; ');
  }
}
