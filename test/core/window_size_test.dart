import 'package:expense_tracker/core/layout/window_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('breakpoints follow DESIGN.md', () {
    expect(WindowSize.fromWidth(360), WindowSize.compact);
    expect(WindowSize.fromWidth(639), WindowSize.compact);
    expect(WindowSize.fromWidth(640), WindowSize.medium);
    expect(WindowSize.fromWidth(1023), WindowSize.medium);
    expect(WindowSize.fromWidth(1024), WindowSize.expanded);
  });
}
