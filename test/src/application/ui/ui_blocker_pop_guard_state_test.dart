import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_pop_guard.dart';

class _Probe extends StatefulWidget {
  const _Probe({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  tearDown(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('the guarded page keeps its State across a blocker cycle', (
    tester,
  ) async {
    var inits = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: UiBlockerPopGuard(child: _Probe(onInit: () => inits++)),
      ),
    );
    expect(inits, 1);

    uiBlocker.show();
    await tester.pump();
    expect(inits, 1);

    uiBlocker.hide();
    await tester.pump();
    expect(inits, 1);
  });
}
