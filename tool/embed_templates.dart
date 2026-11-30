import 'dart:io';

import 'package:path/path.dart' as p;

/// Regenerates `lib/src/render/embedded_templates.dart` from `lib/templates/`.
void main() {
  final templatesDir = Directory('lib/templates');
  if (!templatesDir.existsSync()) {
    stderr.writeln('Expected lib/templates directory in current directory.');
    exitCode = 1;
    return;
  }

  final files = templatesDir.listSync().whereType<File>().toList()
    ..sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));

  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// Run `dart run tool/embed_templates.dart` to regenerate from '
      '`lib/templates/`.',
    )
    ..writeln()
    ..writeln(
      '// Embedded verbatim from `lib/templates/`; template lines can '
      'exceed 80 cols.',
    )
    ..writeln('// ignore_for_file: lines_longer_than_80_chars')
    ..writeln()
    ..writeln('const Map<String, String> embeddedTemplates = {');

  for (final file in files) {
    final name = p.basename(file.path);
    final content = file.readAsStringSync().replaceAll('\r\n', '\n');
    buffer.writeln("  '$name': ${_toDartLiteral(content)},");
  }

  buffer.writeln('};');

  final outFile = File('lib/src/render/embedded_templates.dart')
    ..writeAsStringSync(buffer.toString());
  stdout.writeln('Wrote ${files.length} templates to ${outFile.path}.');
}

String _toDartLiteral(String content) {
  final rawPrefix = content.contains(r'$') || content.contains(r'\') ? 'r' : '';
  if (!content.contains("'''") && !content.endsWith("'")) {
    return "$rawPrefix'''\n$content'''";
  }
  if (!content.contains('"""') && !content.endsWith('"')) {
    return '$rawPrefix"""\n$content"""';
  }
  throw StateError('Template contains both triple-quote delimiters.');
}
