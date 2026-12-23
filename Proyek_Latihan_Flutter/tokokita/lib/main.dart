// =======================================================================
// LAUNCHER UTAMA: APLIKASI PRAKTIKUM PEMROGRAMAN MOBILE
// Mempermudah Mahasiswa Membuka & Screenshot Setiap Tugas
// =======================================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Import seluruh modul tugas
import 'Tugas_Pertemuan_1.dart' as p1;
import 'Tugas_Pertemuan_2.dart' as p2;
import 'Tugas_Pertemuan_3.dart' as p3;
import 'Tugas_Pertemuan_4.dart' as p4;
import 'Tugas_Pertemuan_5.dart' as p5;
import 'Tugas_Pertemuan_6.dart' as p6;
import 'Tugas_Pertemuan_7.dart' as p7;
import 'Tugas_Pertemuan_9.dart' as p9;
import 'Tugas_Pertemuan_10.dart' as p10;
import 'Tugas_Pertemuan_11.dart' as p11;
import 'Tugas_Pertemuan_12.dart' as p12;
import 'Tugas_Pertemuan_13.dart' as p13;
import 'Tugas_Pertemuan_14.dart' as p14;
import 'Gabungan_Progress_Tugas_1_sampai_7.dart' as gabungan;
import 'Quiz_Mobile.dart' as quiz;
import 'UTS_Pemrograman_Mobile_WuxiaWorld.dart' as uts_wuxia;
import 'UTS_Pemrograman_Mobile_Webnovel.dart' as uts_webnovel;

void main() {
  runApp(const MainLauncherApp());
}

class MainLauncherApp extends StatelessWidget {
  const MainLauncherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Portal Tugas Pemrograman Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MenuDashboardScreen(),
    );
  }
}

class MenuDashboardScreen extends StatelessWidget {
  const MenuDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Praktikum Mobile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Banner Info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.indigo),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pilih modul tugas di bawah ini untuk melihat tampilan aplikasi dan mengambil screenshot.',
                    style: TextStyle(fontSize: 13, color: Colors.indigo),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bagian UTS
          const Text('⭐ UJIAN TENGAH SEMESTER (UTS)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
          const SizedBox(height: 8),
          _buildMenuCard(
            context,
            title: 'UTS - Edisi WuxiaWorld',
            subtitle: 'Font: Lora Serif | Tema: Warm Amber (#8B4513)',
            icon: Icons.auto_stories,
            color: const Color(0xFF8B4513),
            onTap: () => Get.to(() => const uts_wuxia.HalamanDaftarMenu()),
          ),
          _buildMenuCard(
            context,
            title: 'UTS - Edisi Webnovel',
            subtitle: 'Font: Literata E-Reader | Tema: Deep Navy (#1E3A8A)',
            icon: Icons.menu_book,
            color: const Color(0xFF1E3A8A),
            onTap: () => Get.to(() => const uts_webnovel.HalamanDaftarMenu()),
          ),
          const Divider(height: 28),

          // Bagian Quiz
          const Text('☕ TUGAS QUIZ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.brown)),
          const SizedBox(height: 8),
          _buildMenuCard(
            context,
            title: 'Quiz - Aplikasi KopiKita',
            subtitle: '3 Screen (Welcome, Catalog, Detail) + Komponen Kustom',
            icon: Icons.coffee,
            color: const Color(0xFF6F4E37),
            onTap: () => Get.to(() => const quiz.WelcomeScreen()),
          ),
          const Divider(height: 28),

          // Bagian Gabungan
          const Text('🚀 PROYEK LENGKAP (PROGRESS 1 - 7)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.teal)),
          const SizedBox(height: 8),
          _buildMenuCard(
            context,
            title: 'TokoKita - Integrasi Lengkap',
            subtitle: 'Model, Widget, Layout, Routing, GetX & REST API',
            icon: Icons.storefront,
            color: Colors.teal,
            onTap: () {
              if (!Get.isRegistered<gabungan.CartController>()) {
                Get.put(gabungan.CartController());
              }
              Get.to(() => const gabungan.TokoKitaMainScreen());
            },
          ),
          const Divider(height: 28),

          // Bagian Tugas Praktikum Satuan
          const Text('📚 TUGAS PRAKTIKUM PERTEMUAN (1 s.d. 7)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 8),
          _buildMenuCard(
            context,
            title: 'Pertemuan 1: Starter TokoKita',
            subtitle: 'Pengantar Flutter & Uji Interaksi Counter',
            icon: Icons.looks_one,
            color: Colors.blue,
            onTap: () => Get.to(() => const p1.TokoKitaHomePage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 2: Dasar Dart & OOP',
            subtitle: 'Model Product, Diskon, Stok & Output Terminal',
            icon: Icons.looks_two,
            color: Colors.indigo,
            onTap: () => Get.to(() => const ScreenOutputPertemuan2()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 3: Widget Dasar',
            subtitle: 'ProductCard, Lifecycle initState/dispose & Favorit',
            icon: Icons.looks_3,
            color: Colors.cyan.shade800,
            onTap: () => Get.to(() => const p3.Pertemuan3App()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 4: Layout & UI',
            subtitle: 'Container, Stack & Positioned Badge, 15 Produk',
            icon: Icons.looks_4,
            color: Colors.deepPurple,
            onTap: () => Get.to(() => const p4.HomePageTokoKita()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 5: Navigasi & Routing',
            subtitle: 'Named Routes, Detail Selector & BottomNav 3 Tab',
            icon: Icons.looks_5,
            color: Colors.blue.shade800,
            onTap: () => Get.to(() => const p5.MainPage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 6: State Management GetX',
            subtitle: 'CartController, Obx Badge, Ubah Kuantitas & Checkout',
            icon: Icons.looks_6,
            color: Colors.indigo.shade900,
            onTap: () {
              if (!Get.isRegistered<p6.CartController>()) {
                Get.put(p6.CartController());
              }
              Get.to(() => const p6.HomePageGetX());
            },
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 7: REST API Fakestore',
            subtitle: 'http, FutureBuilder, Error Retry & RefreshIndicator',
            icon: Icons.filter_7,
            color: Colors.teal.shade800,
            onTap: () => Get.to(() => const p7.HomePageRestApi()),
          ),
          const Divider(height: 28),

          // Bagian Tugas Praktikum Lanjutan (Pertemuan 9 - 14)
          const Text('🚀 TUGAS PRAKTIKUM LANJUTAN (9 s.d. 14)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          const SizedBox(height: 8),
          _buildMenuCard(
            context,
            title: 'Pertemuan 9: Local Storage',
            subtitle: 'Wishlist SharedPreferences & Riwayat Pesanan SQLite CRUD',
            icon: Icons.storage,
            color: Colors.teal.shade700,
            onTap: () => Get.to(() => const p9.Pertemuan9LocalStoragePage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 10: Integrasi Firebase',
            subtitle: 'Firebase Auth, Isolasi UID & Riwayat Order StreamBuilder',
            icon: Icons.local_fire_department,
            color: Colors.deepOrange.shade700,
            onTap: () => Get.to(() => const p10.Pertemuan10FirebasePage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 11: UI Lanjutan & Animasi',
            subtitle: 'ThemeData Konsisten, AnimatedScale, Explicit & Hero',
            icon: Icons.animation,
            color: Colors.purple.shade700,
            onTap: () => Get.to(() => const p11.Pertemuan11AnimasiPage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 12: Push Notification',
            subtitle: 'FCM Foreground/Background, Notifikasi Lokal & Maps API',
            icon: Icons.notifications_active,
            color: Colors.blue.shade800,
            onTap: () => Get.to(() => const p12.Pertemuan12NotifikasiPage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 13: Fitur Perangkat',
            subtitle: 'Kamera/Galeri Profil, GPS Checkout, Accelerometer & Izin',
            icon: Icons.sensors,
            color: Colors.green.shade800,
            onTap: () => Get.to(() => const p13.Pertemuan13DevicePage()),
          ),
          _buildMenuCard(
            context,
            title: 'Pertemuan 14: Persiapan Project',
            subtitle: 'Perencanaan Project Akhir, Unit/Widget Test & Build APK',
            icon: Icons.assignment_turned_in,
            color: Colors.blueGrey.shade800,
            onTap: () => Get.to(() => const p14.Pertemuan14PersiapanPage()),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

// Layar viewer khusus untuk Pertemuan 2 (karena Pertemuan 2 berbasis Dart Console)
class ScreenOutputPertemuan2 extends StatelessWidget {
  const ScreenOutputPertemuan2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 2: Dasar Dart'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Model Data & 8 Produk Dummy TokoKita:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ...p2.dummyProducts.map((prod) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade50,
                    child: Text('${prod.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Rp ${prod.price.toStringAsFixed(0)} | Stok: ${prod.stock} (${prod.getStatusStok()})'),
                  trailing: prod is p2.DiscountedProduct
                      ? Chip(
                          label: Text('-${prod.iniBuatDiskon.toStringAsFixed(0)}%'),
                          backgroundColor: Colors.red.shade50,
                        )
                      : null,
                ),
              )),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.terminal),
            label: const Text('Petunjuk Uji di Terminal: jalankan dart "Tugas_Pertemuan_2.dart"'),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
