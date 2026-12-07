import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruqya/shared/widgets/content_width.dart';

Future<EdgeInsets> _paddingAt(WidgetTester tester, double width) async {
  late EdgeInsets padding;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: Size(width, 1000)),
      child: Builder(builder: (context) {
        padding = ContentWidth.padding(context, top: 8, bottom: 32);
        return const SizedBox();
      }),
    ),
  );
  return padding;
}

void main() {
  testWidgets('phones keep the default side padding', (tester) async {
    expect(await _paddingAt(tester, 400), const EdgeInsets.fromLTRB(16, 8, 16, 32));
  });

  testWidgets('tablets center the content at the maximum width', (tester) async {
    for (final width in [600.0, 800.0]) {
      final padding = await _paddingAt(tester, width);
      expect(width - padding.horizontal, lessThanOrEqualTo(ContentWidth.max));
      expect(padding.left, padding.right);
      expect(padding.left, greaterThanOrEqualTo(16));
    }
    expect((await _paddingAt(tester, 800)).left, 40);
  });
}
