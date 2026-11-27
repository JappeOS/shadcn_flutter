import 'package:test/test.dart';

import '../bin/material_icons_generator.dart';

void main() {
  test('extracts exact names, variants and aliases from Icons only', () {
    expect(
      materialIconNames('''
class Other {
  static const IconData unrelated = IconData(0);
}
abstract final class Icons {
  static const IconData home_outlined = IconData(1);
  @Deprecated('Use home_outlined')
  static const IconData old_home = home_outlined;
  static const IconData home = IconData(2), search = IconData(3);
  static const IconData _private = IconData(4);
  static const String label = 'home';
  static final IconData dynamicIcon = IconData(5);
  final IconData instanceIcon = IconData(6);
}
'''),
      ['home', 'home_outlined', 'old_home', 'search'],
    );
  });

  test('rejects empty or missing Icons classes', () {
    expect(() => materialIconNames('class Icons {}'), throwsStateError);
    expect(() => materialIconNames('class Other {}'), throwsStateError);
  });
}
