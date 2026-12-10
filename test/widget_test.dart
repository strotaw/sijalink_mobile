import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sijalink_mobile/customer/view/customer_package_page.dart';
import 'package:sijalink_mobile/customer/view/customer_profile_page.dart';
import 'package:sijalink_mobile/main.dart';

void main() {
  testWidgets('Pelanggan bisa masuk dan membuka laporan', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SijaLinkApp());
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'pelanggan@sijalink.id',
    );
    await tester.enterText(find.byType(TextField).last, 'pelanggan123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Paket Josjis 2'), findsWidgets);
    await tester.tap(find.byIcon(Icons.headset_mic_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Laporan'), findsOneWidget);
    expect(find.text('WiFi putus tiap malam'), findsOneWidget);
  });

  testWidgets(
    'Pelanggan bisa membuka Paket Saya, Panduan, Tagihan (bayar), dan Profil (ubah no)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SijaLinkApp());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).first,
        'pelanggan@sijalink.id',
      );
      await tester.enterText(find.byType(TextField).last, 'pelanggan123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      // 1. Paket Saya -> Lihat tagihan
      await tester.tap(find.text('Paket Saya'));
      await tester.pumpAndSettle();
      expect(find.text('Detail langganan'), findsOneWidget);
      expect(find.text('SLU-001234'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Lihat tagihan'),
        200,
        scrollable: find.descendant(
          of: find.byType(CustomerPackagePage),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.text('Lihat tagihan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lihat tagihan'));
      await tester.pumpAndSettle();

      // 2. Tagihan & Payment Flow
      expect(find.text('Belum Dibayar'), findsOneWidget);
      expect(find.text('Rincian Tagihan'), findsOneWidget);

      await tester.tap(find.text('Bayar sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih cara bayar'), findsOneWidget);

      await tester.tap(find.text('Transfer Bank (Virtual Account)'));
      await tester.pumpAndSettle();
      expect(find.text('Selesaikan pembayaran'), findsOneWidget);
      expect(find.text('8808 1234 5678 9012'), findsOneWidget);

      await tester.tap(find.text('Saya sudah bayar'));
      await tester.pumpAndSettle();
      expect(find.text('Menunggu Konfirmasi'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // 3. Panduan
      await tester.tap(find.byIcon(Icons.dashboard_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panduan'));
      await tester.pumpAndSettle();
      expect(
        find.text('Internet terasa lambat, apa yang harus dilakukan?'),
        findsOneWidget,
      );
      await tester.tap(
        find.text('Internet terasa lambat, apa yang harus dilakukan?'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Cabut kabel listrik router'), findsOneWidget);

      // 4. Profil & Ubah nomor telepon
      await tester.tap(find.byIcon(Icons.person_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Profil Akun'), findsOneWidget);
      expect(find.text('No. pelanggan SLU-001234'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Ubah'),
        200,
        scrollable: find.descendant(
          of: find.byType(CustomerProfileView),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.text('Ubah'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah'));
      await tester.pumpAndSettle();
      expect(find.text('Ubah nomor telepon'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).last, '081322384353');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('081322384353'), findsOneWidget);
    },
  );
}
