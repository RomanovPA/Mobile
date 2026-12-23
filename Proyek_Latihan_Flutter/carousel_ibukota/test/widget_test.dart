import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carousel_ibukota/main.dart';

void main() {
  testWidgets('CarouselIbukotaApp memuat YAML web dan tombol kiri/kanan berfungsi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CarouselIbukotaApp());
    // Tunggu pembacaan file YAML selesai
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
