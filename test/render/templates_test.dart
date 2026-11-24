import 'dart:io';
import 'dart:isolate';

import 'package:file/local.dart';
import 'package:path/path.dart' as p;
import 'package:space_gen/src/render/embedded_templates.dart';
import 'package:space_gen/src/render/templates.dart';
import 'package:test/test.dart';

void main() {
  group('TemplateProvider', () {
    test('throws an exception if the template does not exist', () {
      final templateProvider = TemplateProvider.defaultLocation();
      expect(
        () => templateProvider.loadTemplate('does_not_exist'),
        throwsA(isA<Exception>()),
      );
      expect(
        () => templateProvider.loadDartTemplate('does_not_exist'),
        throwsA(isA<Exception>()),
      );
    });

    test('throws exception if directory does not exist', () {
      expect(
        () => TemplateProvider.fromDirectory(
          const LocalFileSystem().directory('does_not_exist'),
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('bundled templates load mustache and dart files', () {
      final provider = TemplateProvider.bundled();
      expect(provider.loadTemplate('pubspec').source, contains('packageName'));
      expect(provider.loadDartTemplate('auth'), contains('AuthRequest'));
    });

    test('embedded templates match lib/templates on disk', () async {
      final templatesUri = await Isolate.resolvePackageUri(
        Uri.parse('package:space_gen/templates'),
      );
      expect(templatesUri, isNotNull);
      final dir = Directory.fromUri(templatesUri!);
      final diskFiles = dir.listSync().whereType<File>().toList();

      final diskContents = {
        for (final file in diskFiles)
          p.basename(file.path): file.readAsStringSync().replaceAll(
            '\r\n',
            '\n',
          ),
      };

      expect(
        embeddedTemplates.keys.toSet(),
        equals(diskContents.keys.toSet()),
        reason:
            'Run `dart run tool/embed_templates.dart` to sync '
            'embedded_templates.dart with lib/templates/.',
      );
      for (final entry in diskContents.entries) {
        expect(
          embeddedTemplates[entry.key],
          equals(entry.value),
          reason:
              '${entry.key} is out of sync. Run '
              '`dart run tool/embed_templates.dart` to regenerate.',
        );
      }
    });
  });
}
