import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pour_shift/game/models/tube.dart';
import 'package:pour_shift/game/ui/tube_view.dart';

void main() {
  testWidgets('multiple tubes can create their animations without ticker errors',
      (tester) async {
    final tube = Tube(capacity: 4, layers: const []);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: TubeView(
                    tube: tube,
                    selected: false,
                    completed: false,
                    patternsEnabled: false,
                    invalidToken: 0,
                    onTap: () {},
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(TubeView), findsNWidgets(3));
  });
}
