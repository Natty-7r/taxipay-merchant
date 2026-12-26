import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taxipay_merchant/core/localization.dart';
import 'package:taxipay_merchant/core/widgets/taxi_seats.dart';

Future<void> pumpMap(
  WidgetTester tester, {
  required double width,
  required List<List<String>> rows,
  List<String> side = const [],
  void Function(String)? onTap,
}) async {
  tester.view.physicalSize = Size(width * 3, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    home: Scaffold(
      body: ListView(padding: const EdgeInsets.all(26), children: [
        TaxiSeatMap(rows: rows, sideSeats: side, onTap: onTap, stateOf: (c) => c == 'B2' ? SeatLook.paid : SeatLook.free),
      ]),
    ),
  ));
}

void main() {
  const hiace = [
    ['A1', 'A2'],
    ['B1', 'B2', 'B3'],
    ['C1', 'C2', 'C3'],
    ['D1', 'D2', 'D3', 'D4'],
  ];

  testWidgets('a back row of four plus side seats fits a narrow phone', (tester) async {
    await pumpMap(tester, width: 360, rows: hiace, side: ['S1', 'S2', 'S3']);
    expect(tester.takeException(), isNull);
    expect(find.text('D4'), findsOneWidget);
    expect(find.text('S3'), findsOneWidget);
    expect(find.text('Driver'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

  testWidgets('a very wide layout scrolls sideways instead of shrinking the seats', (tester) async {
    await pumpMap(tester, width: 320, rows: [
      ['A1', 'A2', 'A3', 'A4', 'A5', 'A6'],
    ], side: ['S1', 'S2']);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('tapping a seat reports its code', (tester) async {
    String? tapped;
    await pumpMap(tester, width: 400, rows: hiace, onTap: (c) => tapped = c);
    await tester.tap(find.text('C2'));
    expect(tapped, 'C2');
  });
}
