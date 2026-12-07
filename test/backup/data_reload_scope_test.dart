import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:ruqya/features/backup/data_reload_scope.dart';

import '../helpers/memory_store.dart';

class _Counter extends ChangeNotifier {
  _Counter(this.value);
  final String? value;
}

void main() {
  testWidgets('recreates controllers from storage after a data replacement', (tester) async {
    final store = await memoryStore({'k': 'before'});
    var created = 0;

    await tester.pumpWidget(
      DataReloadScope(
        store: store,
        child: ChangeNotifierProvider(
          create: (_) {
            created++;
            return _Counter(store.getString('k'));
          },
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Builder(builder: (context) => Text(context.watch<_Counter>().value!)),
          ),
        ),
      ),
    );
    expect(find.text('before'), findsOneWidget);

    await store.setString('k', 'after');
    store.markReplaced();
    await tester.pump(); // Old tree torn down.
    expect(find.text('before'), findsNothing);
    await tester.pump(); // New tree built from storage.

    expect(find.text('after'), findsOneWidget);
    expect(created, 2);
  });
}
