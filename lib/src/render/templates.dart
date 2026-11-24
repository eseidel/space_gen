import 'package:file/file.dart';
import 'package:mustache_template/mustache_template.dart';
import 'package:space_gen/src/render/embedded_templates.dart';

class TemplateProvider {
  TemplateProvider.fromDirectory(Directory templateDir)
    : _templateDir = templateDir {
    if (!templateDir.existsSync()) {
      throw Exception('Template directory does not exist: ${templateDir.path}');
    }
  }

  TemplateProvider.bundled() : _templateDir = null;

  TemplateProvider.defaultLocation() : this.bundled();

  final Directory? _templateDir;
  // Reading the same template from disk repeatedly is slow, so cache them.
  // Saves about 4s on rendering the GitHub spec.
  final Map<String, Template> _cache = {};

  String _readTemplate(String fileName) {
    if (_templateDir case final dir?) {
      return dir.childFile(fileName).readAsStringSync();
    }
    final content = embeddedTemplates[fileName];
    if (content == null) {
      throw Exception('Template does not exist: $fileName');
    }
    return content;
  }

  Template loadTemplate(String name) {
    return _cache.putIfAbsent(
      name,
      () => Template(
        _readTemplate('$name.mustache'),
        partialResolver: loadTemplate,
        name: name,
      ),
    );
  }

  String loadDartTemplate(String name) {
    return _readTemplate('$name.dart');
  }
}
