import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AnimatedContainer box shadow lerp crash test', (tester) async {
    bool hasShadow = true;
    await tester.pumpWidget(StatefulBuilder(
      builder: (context, setState) {
        return MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              onTap: () => setState(() => hasShadow = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  boxShadow: hasShadow
                      ? const [BoxShadow(color: Colors.black)]
                      : null,
                ),
              ),
            ),
          ),
        );
      },
    ));
    await tester.tap(find.byType(GestureDetector));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  });
}
