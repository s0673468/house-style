import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_style/house_style.dart';
import 'package:json_schema/json_schema.dart';

void main() {
  final root = Directory.current.parent;

  test('tokens conform to their JSON Schema', () {
    final schema = JsonSchema.create(
      jsonDecode(File('${root.path}/tokens.schema.json').readAsStringSync()),
    );
    final tokens =
        jsonDecode(File('${root.path}/tokens.json').readAsStringSync())
            as Map<String, dynamic>;
    final result = schema.validate(tokens);
    expect(result.isValid, isTrue, reason: '${result.errors}');

    final color = tokens['color'] as Map<String, dynamic>;
    expect(
      schema.validate({
        ...tokens,
        'color': {...color}..remove('ground'),
      }).isValid,
      isFalse,
    );
    expect(
      schema.validate({
        ...tokens,
        'color': {...color, 'ground': 'blue'},
      }).isValid,
      isFalse,
    );
  });

  test('Dart, CSS and Kotlin mirrors regenerate byte for byte', () async {
    final scratch = await Directory.systemTemp.createTemp('house-style-drift-');
    addTearDown(() => scratch.delete(recursive: true));
    for (final path in [
      'tool/generate.dart',
      'tokens.json',
      'compose/House.kt',
      for (final letter in const ['P', 'R', 'T'])
        'icons/$letter/android/drawable/ic_launcher_foreground.xml',
    ]) {
      await Directory(
        '${scratch.path}/${File(path).parent.path}',
      ).create(recursive: true);
      await File('${root.path}/$path').copy('${scratch.path}/$path');
    }
    final result = await Process.run(
      Platform.resolvedExecutable.endsWith('dart')
          ? Platform.resolvedExecutable
          : 'dart',
      ['run', 'tool/generate.dart'],
      workingDirectory: scratch.path,
    );
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    for (final path in [
      'flutter/lib/src/tokens.g.dart',
      'css/tokens.css',
      'compose/House.kt',
    ]) {
      expect(
        File('${scratch.path}/$path').readAsBytesSync(),
        orderedEquals(File('${root.path}/$path').readAsBytesSync()),
        reason: '$path changed. Run dart run tool/generate.dart.',
      );
    }
  });

  test('the web parts use only values and fonts that exist', () {
    final css = File('${root.path}/css/house.css').readAsStringSync();
    final defined = {
      for (final sheet in [
        css,
        File('${root.path}/css/tokens.css').readAsStringSync(),
      ])
        for (final match in RegExp(r'(--[\w-]+)\s*:').allMatches(sheet))
          match[1]!,
    };
    final used = {
      for (final match in RegExp(r'var\((--[\w-]+)').allMatches(css)) match[1]!,
    };
    expect(used, isNotEmpty);
    expect(used.difference(defined), isEmpty);
    final fonts = RegExp(r'url\("(fonts/[^"]+)"\)').allMatches(css);
    expect(fonts, hasLength(4));
    for (final font in fonts) {
      expect(File('${root.path}/css/${font[1]}').existsSync(), isTrue);
    }
    // Colours come from the values file, never from here.
    expect(RegExp(r'#[0-9a-fA-F]{3,8}\b').hasMatch(css), isFalse);
  });

  test(
    'every text and status token meets the contrast floor on all surfaces',
    () {
      const text = {
        'text': HsColors.text,
        'soft': HsColors.soft,
        'quiet': HsColors.quiet,
        'sand': HsColors.sand,
        'sea': HsColors.sea,
        'seaLight': HsColors.seaLight,
        'good': HsColors.good,
        'care': HsColors.care,
        'textPrimary': HsColors.textPrimary,
        'textSecondary': HsColors.textSecondary,
        'textMuted': HsColors.textMuted,
        'textDisabled': HsColors.textDisabled,
        'accent': HsColors.accent,
        'success': HsStatus.success,
        'attention': HsStatus.attention,
        'danger': HsStatus.danger,
        'info': HsStatus.info,
        'neutral': HsStatus.neutral,
      };
      const surfaces = {
        'ground': HsColors.ground,
        'lift': HsColors.lift,
        'lift2': HsColors.lift2,
        'sandWash': HsColors.sandWash,
        'canvas': HsColors.canvas,
        'panel': HsColors.panel,
        'raised': HsColors.raised,
        'accentWash': HsColors.accentWash,
      };
      for (final foreground in text.entries) {
        for (final background in surfaces.entries) {
          expect(
            _contrast(foreground.value, background.value),
            greaterThanOrEqualTo(HsA11y.minTextContrast),
            reason: '${foreground.key} on ${background.key}',
          );
        }
      }
      // What is written on the band of a chart, and on solid sand.
      for (final (ink, fill) in const [
        (HsColors.soft, HsColors.seaWash),
        (HsColors.sea, HsColors.seaWash),
        (HsColors.onSand, HsColors.sand),
        (HsColors.onAccent, HsColors.accent),
        (HsMainButton.label, HsMainButton.fill),
      ]) {
        expect(
          _contrast(ink, fill),
          greaterThanOrEqualTo(HsA11y.minTextContrast),
        );
      }
    },
  );
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}
