import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A clipboard for a test, in place of the platform's.
class FakeClipboard {
  /// Installs a clipboard that holds [text] until the test ends.
  FakeClipboard(WidgetTester tester, {this.text}) {
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, _handle);
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
  }

  /// What was last copied.
  String? text;

  Future<Object?> _handle(MethodCall call) async {
    switch (call.method) {
      case 'Clipboard.hasStrings':
        return {'value': text?.isNotEmpty ?? false};
      case 'Clipboard.getData':
        return {'text': text};
      case 'Clipboard.setData':
        text = (call.arguments as Map<Object?, Object?>)['text'] as String?;
    }
    return null;
  }
}
