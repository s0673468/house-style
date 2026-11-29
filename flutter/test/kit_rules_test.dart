import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the public kit has no app names or app-specific imports', () {
    final candidates = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    expect(candidates, isNotEmpty);

    // Consume strings before comments so a quoted URL or slash sequence stays
    // intact. Keep newlines so the dependency rule sees each directive.
    final tokens = RegExp(
      r"""'''[\s\S]*?'''"""
      r'''|"""[\s\S]*?"""'''
      r"""|'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|//[^\n]*|/\*[\s\S]*?\*/""",
    );
    final appName = RegExp(r'\b(?:Recall|Track|Health)\b');
    final package = RegExp(
      r"""\b(?:import|export)\s+[^;]*['"]package:(?:supabase\w*|health_shared|google_fonts)(?:/|['"])""",
    );
    for (final file in candidates) {
      final source = file.readAsStringSync().replaceAllMapped(tokens, (match) {
        final token = match[0]!;
        return token.startsWith('/') ? ' ' : token;
      });
      expect(appName.hasMatch(source), isFalse, reason: file.path);
      expect(package.hasMatch(source), isFalse, reason: file.path);
    }
  });
}
