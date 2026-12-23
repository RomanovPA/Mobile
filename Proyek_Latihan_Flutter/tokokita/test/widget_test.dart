import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tokokita/Tugas_Pertemuan_2.dart' as p2;
import 'package:tokokita/Tugas_Pertemuan_3.dart' as p3;
import 'package:tokokita/Tugas_Pertemuan_9.dart' as p9;
import 'package:tokokita/Tugas_Pertemuan_10.dart' as p10;
import 'package:tokokita/Tugas_Pertemuan_11.dart' as p11;
import 'package:tokokita/Tugas_Pertemuan_12.dart' as p12;
import 'package:tokokita/Tugas_Pertemuan_13.dart' as p13;
import 'package:tokokita/Tugas_Pertemuan_14.dart' as p14;
import 'package:tokokita/main.dart';

void main() {
  // =====================================================================
  // UNIT TEST (Pertemuan 14 Langkah 2 & Tugas Mandiri)
  // =====================================================================

  group('Unit Test Logika TokoKita (Pertemuan 2 & 9)', () {
    test('hitungHargaSetelahDiskon menghitung potongan persen dengan benar', () {
      expect(p2.hitungHargaSetelahDiskon(100000, iniBuatDiskon: 20), 80000);
      expect(p2.hitungHargaSetelahDiskon(50000), 50000);
    });

    test('hitungTotalBelanja menjumlahkan harga seluruh produk di keranjang', () {
      final keranjang = [
        p2.Product(
          id: 1,
          name: 'Kemeja',
          price: 150000,
          imageUrl: '',
          category: 'Fashion',
          stock: 10,
        ),
        p2.Product(
          id: 2,
          name: 'Sepatu',
          price: 350000,
          imageUrl: '',
          category: 'Fashion',
          stock: 3,
        ),
      ];

      expect(p2.hitungTotalBelanja(keranjang), 500000);
      expect(keranjang[0].getStatusStok(), 'Tersedia');
      expect(keranjang[1].getStatusStok(), 'Stok Terbatas');
    });

    test('OrderDatabase CRUD (insert, search WHERE, update status, delete)', () async {
      final db = p9.OrderDatabase.instance;
      final newId = await db.insertOrder(
        const p9.OrderRecord(
          tanggal: '2026-12-16 19:00',
          daftarItem: 'Laptop Stand Test',
          totalHarga: 120000,
          status: 'Diproses',
        ),
      );

      final cari = await db.cariPesananWhere(statusFilter: 'Diproses', kataKunci: 'Laptop Stand Test');
      expect(cari.any((o) => o.id == newId), isTrue);

      await db.updateOrderStatus(newId, 'Selesai');
      final sesudahUpdate = await db.cariPesananWhere(statusFilter: 'Selesai', kataKunci: 'Laptop Stand Test');
      expect(sesudahUpdate.any((o) => o.id == newId && o.status == 'Selesai'), isTrue);

      await db.deleteOrder(newId);
      final sesudahDelete = await db.cariPesananWhere(kataKunci: 'Laptop Stand Test');
      expect(sesudahDelete.any((o) => o.id == newId), isFalse);
    });
  });

  // =====================================================================
  // WIDGET TEST (Pertemuan 14 Langkah 2 & Verifikasi Pertemuan 9 - 14)
  // =====================================================================

  group('Widget Test UI TokoKita', () {
    testWidgets('ProductCard menampilkan nama produk dan harga Rupiah', (WidgetTester tester) async {
      final sampleProduct = p3.Product(
        id: 1,
        name: 'Sepatu Sneakers TokoKita',
        price: 275000,
        category: 'Fashion',
        stock: 8,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: p3.ProductCard(product: sampleProduct),
          ),
        ),
      );

      expect(find.text('Sepatu Sneakers TokoKita'), findsOneWidget);
      expect(find.text('Rp 275000'), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);
    });

    testWidgets('Portal Praktikum Mobile menampilkan menu Pertemuan 9-14', (WidgetTester tester) async {
      await tester.pumpWidget(const MainLauncherApp());
      expect(find.text('Portal Praktikum Mobile'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Pertemuan 14: Persiapan Project'),
        300,
      );
      expect(find.text('Pertemuan 9: Local Storage'), findsOneWidget);
      expect(find.text('Pertemuan 14: Persiapan Project'), findsOneWidget);
    });

    testWidgets('Pertemuan 9, 10, 11, 12, 13, 14 merender tanpa error', (WidgetTester tester) async {
      // Pertemuan 9
      await tester.pumpWidget(const MaterialApp(home: p9.Pertemuan9LocalStoragePage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 9: Local Storage'), findsOneWidget);

      // Pertemuan 10
      await tester.pumpWidget(const MaterialApp(home: p10.Pertemuan10FirebasePage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 10: Firebase Auth'), findsOneWidget);

      // Pertemuan 11
      await tester.pumpWidget(const MaterialApp(home: p11.Pertemuan11AnimasiPage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 11: UI & Animasi'), findsOneWidget);
      expect(find.byType(p11.AddToCartButton), findsWidgets);

      // Pertemuan 12
      await tester.pumpWidget(const MaterialApp(home: p12.Pertemuan12NotifikasiPage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 12: Push Notification'), findsOneWidget);

      // Pertemuan 13
      await tester.pumpWidget(const MaterialApp(home: p13.Pertemuan13DevicePage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 13: Fitur Perangkat'), findsOneWidget);

      // Pertemuan 14
      await tester.pumpWidget(const MaterialApp(home: p14.Pertemuan14PersiapanPage()));
      await tester.pumpAndSettle();
      expect(find.text('Pertemuan 14: Persiapan Project'), findsOneWidget);
    });
  });
}
