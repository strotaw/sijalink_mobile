import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sijalink_mobile/main.dart';

void main() {
  testWidgets('Pelanggan bisa masuk dan membuka laporan', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SijaLinkApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'pelanggan@sijalink.id',
    );
    await tester.enterText(find.byType(TextField).last, 'pelanggan123');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Paket Josjis 2'), findsWidgets);
    await tester.tap(find.byIcon(Icons.headset_mic_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Laporan'), findsOneWidget);
    expect(find.text('WiFi putus tiap malam'), findsOneWidget);
  });
}
