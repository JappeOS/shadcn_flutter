import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:args/args.dart';

/// Run from any directory; paths are resolved relative to this script.
void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption('flutter-sdk', help: 'Override the project Flutter SDK path.')
    ..addFlag('help', abbr: 'h', negatable: false);
  final options = parser.parse(arguments);
  if (options['help'] as bool) {
    print('Generate lib/src/icons/material_icons.dart\n${parser.usage}');
    return;
  }
  if (options.rest.isNotEmpty) {
    throw ArgumentError('Unexpected arguments: ${options.rest.join(' ')}');
  }

  final root = Platform.script.resolve('../../');
  final sdk = options['flutter-sdk'] as String?;
  final Uri flutterPackage;
  if (sdk != null) {
    flutterPackage = Directory(sdk).absolute.uri.resolve('packages/flutter/');
  } else {
    final config = File.fromUri(root.resolve('.dart_tool/package_config.json'));
    if (!config.existsSync()) {
      throw StateError(
        'Run flutter pub get in the repository root first, '
        'or pass --flutter-sdk /path/to/flutter.',
      );
    }
    final json = jsonDecode(config.readAsStringSync()) as Map<String, dynamic>;
    final flutter = (json['packages'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((package) => package['name'] == 'flutter');
    flutterPackage = Directory.fromUri(
      config.uri.resolve(flutter['rootUri'] as String),
    ).uri;
  }

  final source = File.fromUri(
    flutterPackage.resolve('lib/src/material/icons.dart'),
  );
  final names = materialIconNames(source.readAsStringSync());
  final output = StringBuffer('''// GENERATED CODE - DO NOT MODIFY BY HAND.
// Regenerate: dart run gen/bin/material_icons_generator.dart

// Include Flutter's deprecated aliases for name lookup compatibility.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart' show IconData, Icons;

/// Material icons indexed by their exact Flutter constant names.
///
/// For example: `kMaterialIcons['home_outlined']`.
/// Unknown names return null. Use `?? Icons.help_outline` for a fallback.
/// Includes variants and deprecated aliases from the SDK used to generate it.
/// Using this full map retains all referenced icons in the application font.
const Map<String, IconData> kMaterialIcons = {
''');
  for (final name in names) {
    output.writeln("  '$name': Icons.$name,");
  }
  output.writeln('};');
  final target = File.fromUri(
    root.resolve('lib/src/icons/material_icons.dart'),
  );
  target.writeAsStringSync(output.toString());
  final format = Process.runSync(Platform.resolvedExecutable, [
    'format',
    target.path,
  ]);
  if (format.exitCode != 0) {
    throw StateError('Could not format generated map: ${format.stderr}');
  }
  print('Generated ${names.length} Material icon mappings.');
}

/// Extract public static IconData constants only from Flutter's Icons class.
List<String> materialIconNames(String source) {
  final unit = parseString(content: source).unit;
  final icons = unit.declarations.whereType<ClassDeclaration>().singleWhere(
    (declaration) => declaration.name.lexeme == 'Icons',
  );
  final names = <String>[];
  for (final field in icons.members.whereType<FieldDeclaration>()) {
    if (!field.isStatic ||
        !field.fields.isConst ||
        field.fields.type?.toSource() != 'IconData') {
      continue;
    }
    for (final variable in field.fields.variables) {
      final name = variable.name.lexeme;
      if (!name.startsWith('_')) names.add(name);
    }
  }
  if (names.isEmpty) {
    throw StateError(
      'No Material icon constants found; output was not changed.',
    );
  }
  return names..sort();
}
