import 'package:flutter/material.dart';

void main() {
  runApp(const TokoKitaApp());
}

// Widget utama aplikasi TokoKita
class TokoKitaApp extends StatelessWidget {
  const TokoKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TokoKita - Pertemuan 1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TokoKitaHomePage(),
    );
  }
}

// Halaman Beranda Starter TokoKita
class TokoKitaHomePage extends StatefulWidget {
  const TokoKitaHomePage({super.key});

  @override
  State<TokoKitaHomePage> createState() => _TokoKitaHomePageState();
}

class _TokoKitaHomePageState extends State<TokoKitaHomePage> {
  int jumlahKlikTombol = 0;

  void tambahHitunganKlik() {
    setState(() {
      jumlahKlikTombol++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TokoKita - Starter App'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: Colors.indigo,
              ),
              const SizedBox(height: 16),
              const Text(
                'Selamat Datang di TokoKita!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Aplikasi Toko Online Sederhana\nPraktikum Pemrograman Mobile - Pertemuan 1',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              const Text(
                'Uji Coba Interaksi & Hot Reload:',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                'Tombol ditekan: $jumlahKlikTombol kali',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: tambahHitunganKlik,
        tooltip: 'Tambah',
        child: const Icon(Icons.add),
      ),
    );
  }
}
