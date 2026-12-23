import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_app/carousel_ibukota.dart';
import 'package:firebase_auth_app/main.dart';

void main() {
  testWidgets('Smoke test layar panduan Firebase', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiFirebaseAuth(
      firebaseTersambung: false,
      pesanInisialisasi: null,
    ));

    expect(find.text('Setup Firebase Diperlukan'), findsOneWidget);
    expect(find.text('Pratinjau Tampilan UI Login'), findsOneWidget);
    expect(find.text('Pratinjau Carousel Ibukota'), findsOneWidget);
  });

  testWidgets('LayarFormAuth menampilkan tombol Masuk dengan Google', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LayarFormAuth()));

    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Masuk dengan Email'), findsOneWidget);
  });

  testWidgets('HalamanCarouselIbukota memuat YAML web dan tombol kiri/kanan berfungsi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HalamanCarouselIbukota()));
    await tester.pumpAndSettle();

    expect(find.text('Ibukota Dunia'), findsOneWidget);
    expect(find.text('Jelajah Ibukota Dunia'), findsOneWidget);
    expect(find.byType(CarouselView), findsOneWidget);
    expect(find.textContaining('Slide 1/6'), findsOneWidget);

    // Klik tombol panah kanan transparan
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Slide 2/6'), findsOneWidget);

    // Klik tombol panah kiri transparan kembali ke 1/6
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Slide 1/6'), findsOneWidget);
  });
}
