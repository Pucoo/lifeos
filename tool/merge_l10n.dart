// Merges l10n_parts/<name>.en.arb and l10n_parts/<name>.vi.arb into
// lib/l10n/app_en.arb and lib/l10n/app_vi.arb.
//
// Fails on a duplicate key, or when a text key exists in one language only.
// Run: dart run tool/merge_l10n.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final parts = Directory('l10n_parts');
  if (!parts.existsSync()) {
    stderr.writeln('l10n_parts/ not found. Run from the project root.');
    exit(2);
  }
  final merged = {
    for (final lang in ['en', 'vi']) lang: _merge(parts, lang),
  };
  final en = merged['en']!;
  final vi = merged['vi']!;
  Set<String> textKeys(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@')).toSet();
  final missingInVi = textKeys(en).difference(textKeys(vi));
  final missingInEn = textKeys(vi).difference(textKeys(en));
  if (missingInVi.isNotEmpty || missingInEn.isNotEmpty) {
    if (missingInVi.isNotEmpty) {
      stderr.writeln('Missing in vi: ${missingInVi.toList()..sort()}');
    }
    if (missingInEn.isNotEmpty) {
      stderr.writeln('Missing in en: ${missingInEn.toList()..sort()}');
    }
    exit(1);
  }
  // Placeholder metadata lives in the template (en) only.
  vi.removeWhere((k, _) => k.startsWith('@'));
  for (final lang in ['en', 'vi']) {
    final out = <String, dynamic>{'@@locale': lang, ...merged[lang]!};
    final keys = out.keys.toList();
    File(
      'lib/l10n/app_$lang.arb',
    ).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(out)}\n');
    stdout.writeln(
      'app_$lang.arb: ${keys.where((k) => !k.startsWith('@')).length} keys',
    );
  }
}

Map<String, dynamic> _merge(Directory parts, String lang) {
  final files =
      parts
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.$lang.arb'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final result = <String, dynamic>{};
  final owner = <String, String>{};
  for (final file in files) {
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final keys = data.keys.toList()
      ..sort((a, b) => _sortKey(a).compareTo(_sortKey(b)));
    for (final key in keys) {
      if (key == '@@locale') continue;
      if (result.containsKey(key)) {
        stderr.writeln(
          'Duplicate key "$key" in ${file.path} and ${owner[key]}',
        );
        exit(1);
      }
      result[key] = data[key];
      owner[key] = file.path;
    }
  }
  return result;
}

// Keeps "@key" metadata right after "key".
String _sortKey(String key) =>
    key.startsWith('@') ? '${key.substring(1)}~' : key;
