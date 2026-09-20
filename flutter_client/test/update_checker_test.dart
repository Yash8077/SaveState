import 'package:flutter_test/flutter_test.dart';
import 'package:savestate/services/update_checker.dart';

void main() {
  test('buildFromTag reads apk-N', () {
    expect(buildFromTag('apk-142'), 142);
    expect(buildFromTag('v1.0.9'), 9);
  });

  test('buildFromPackage prefers buildNumber', () {
    expect(buildFromPackage('1.0.0', '141'), 141);
    expect(buildFromPackage('1.0.88', ''), 88);
  });

  test('displayVersion uses 1.0.N when the label is a tag', () {
    expect(displayVersion('1.0.142', 142), '1.0.142');
    expect(displayVersion('apk-7', 7), '1.0.7');
  });
}
