import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// =======================================================================
// PROGRAM AMBIL LIST DATA POST DARI INTERNET (FETCH LIST OF POSTS)
// Mengambil 100 data post dari: https://jsonplaceholder.typicode.com/posts
// Dilengkapi:
// 1. Indikator visual buffering (loading card & spinner)
// 2. On-Screen Debug Dashboard (Banner status & popup riwayat log)
// 3. Real-time timestamp & click counter
// 4. Console log output
// =======================================================================

// 1. MODEL DATA POST (Cetakan per-satu item post)
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  // Mengubah Map JSON menjadi objek Post
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }
}

// 2. MAIN APPLICATION
void main() {
  runApp(const AplikasiAmbilPost());
}

class AplikasiAmbilPost extends StatelessWidget {
  const AplikasiAmbilPost({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fetch List of Posts + Debug Panel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HalamanListPost(),
    );
  }
}

// 3. HALAMAN UTAMA DENGAN ON-SCREEN DEBUGGING & BUFFERING
class HalamanListPost extends StatefulWidget {
  const HalamanListPost({super.key});

  @override
  State<HalamanListPost> createState() => _HalamanListPostState();
}

class _HalamanListPostState extends State<HalamanListPost> {
  late Future<List<Post>> dataListPostMendatang;

  // Variabel untuk Debugging & Pemantauan Jaringan
  String waktuTerakhirRefresh = 'Baru saja';
  int jumlahKlikRefresh = 0;
  int? statusCodeTerakhir;
  int latencyMs = 0;
  int jumlahDataLoaded = 0;
  final List<String> riwayatLogDebug = [];

  @override
  void initState() {
    super.initState();
    _perbaruiWaktu();
    dataListPostMendatang = _ambilDataDenganDebug();
  }

  void _perbaruiWaktu() {
    final now = DateTime.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    final detik = now.second.toString().padLeft(2, '0');
    waktuTerakhirRefresh = '$jam:$menit:$detik WIB';
  }

  void _catatLog(String pesan) {
    final now = DateTime.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    final detik = now.second.toString().padLeft(2, '0');
    final entry = '[$jam:$menit:$detik] $pesan';
    riwayatLogDebug.insert(0, entry); // Masukkan log paling baru di atas
    // Batasi maksimum 30 log
    if (riwayatLogDebug.length > 30) {
      riwayatLogDebug.removeLast();
    }
    // Cetak ke console terminal juga
    print(entry);
  }

  // Fungsi HTTP GET yang mengukur waktu respon & mencatat status debug
  Future<List<Post>> _ambilDataDenganDebug() async {
    final stopwatch = Stopwatch()..start();
    _catatLog('🌐 [DEBUG] Mengirim HTTP GET ke https://jsonplaceholder.typicode.com/posts');

    try {
      final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
      final respon = await http.get(url);

      // Jeda visual 600ms agar animasi loading terlihat nyaman oleh mata
      await Future.delayed(const Duration(milliseconds: 600));
      stopwatch.stop();

      final durasi = stopwatch.elapsedMilliseconds;
      statusCodeTerakhir = respon.statusCode;
      latencyMs = durasi;

      _catatLog('📥 [DEBUG] Respon diterima! Status: ${respon.statusCode} (${durasi}ms)');

      if (respon.statusCode == 200) {
        final List<dynamic> dataJson = jsonDecode(respon.body);
        final hasilList = dataJson
            .map((item) => Post.fromJson(item as Map<String, dynamic>))
            .toList();

        jumlahDataLoaded = hasilList.length;
        _catatLog('✅ [DEBUG] Berhasil mem-parsing ${hasilList.length} objek Post!');
        return hasilList;
      } else {
        _catatLog('❌ [DEBUG] Server mengembalikan error kode ${respon.statusCode}');
        throw Exception('Gagal memuat list post! Status: ${respon.statusCode}');
      }
    } catch (e) {
      stopwatch.stop();
      _catatLog('❌ [DEBUG ERROR] $e');
      rethrow;
    }
  }

  // Fungsi saat tombol Refresh ditekan
  void refreshData() {
    jumlahKlikRefresh++;
    _perbaruiWaktu();
    _catatLog('🔄 [USER] Tombol refresh ditekan (Klik #$jumlahKlikRefresh)');

    // Munculkan notifikasi pop-up di bawah layar
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Merefresh data... (#$jumlahKlikRefresh pada $waktuTerakhirRefresh)',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.teal.shade800,
      ),
    );

    setState(() {
      dataListPostMendatang = _ambilDataDenganDebug();
    });
  }

  // Menampilkan Bottom Sheet Riwayat Log Debugging
  void _bukaModalDebugLog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar drag
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade600,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.terminal, color: Colors.lightGreenAccent),
                          SizedBox(width: 8),
                          Text(
                            'Live Debug Console',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Ringkasan Cepat
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade800),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _itemRingkasan('Status', '${statusCodeTerakhir ?? "-"} OK', Colors.lightGreenAccent),
                        _itemRingkasan('Latency', '${latencyMs}ms', Colors.amberAccent),
                        _itemRingkasan('Total Data', '$jumlahDataLoaded Item', Colors.cyanAccent),
                        _itemRingkasan('Refresh', '#$jumlahKlikRefresh', Colors.white),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Riwayat Log Jaringan:',
                    style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: riwayatLogDebug.isEmpty
                        ? const Center(
                            child: Text('Belum ada log', style: TextStyle(color: Colors.grey)),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: riwayatLogDebug.length,
                            itemBuilder: (context, index) {
                              final log = riwayatLogDebug[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2.5),
                                child: Text(
                                  log,
                                  style: const TextStyle(
                                    color: Colors.lightGreenAccent,
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _itemRingkasan(String judul, String nilai, Color warna) {
    return Column(
      children: [
        Text(judul, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        const SizedBox(height: 2),
        Text(nilai, style: TextStyle(color: warna, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Post (List + Debug)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Terakhir refresh: $waktuTerakhirRefresh (Klik: #$jumlahKlikRefresh)',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // Tombol Buka Panel Debugging di Layar
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Lihat Panel & Log Debugging',
            onPressed: _bukaModalDebugLog,
          ),
          // Tombol Refresh Data
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Klik untuk Refresh Data',
            onPressed: refreshData,
          ),
        ],
      ),
      body: Column(
        children: [
          // ===============================================================
          // BANNER STATUS DEBUGGING LANGSUNG DI ATAS DAFTAR
          // ===============================================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: Colors.teal.shade50,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (statusCodeTerakhir == 200) ? Colors.green.shade700 : Colors.orange.shade800,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, size: 8, color: Colors.white),
                      const SizedBox(width: 5),
                      Text(
                        statusCodeTerakhir == null ? 'CONNECTING...' : 'HTTP $statusCodeTerakhir OK',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '⚡ ${latencyMs}ms',
                  style: TextStyle(color: Colors.teal.shade900, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Text(
                  '📦 $jumlahDataLoaded post',
                  style: TextStyle(color: Colors.teal.shade900, fontSize: 12),
                ),
                const Spacer(),
                InkWell(
                  onTap: _bukaModalDebugLog,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.teal.shade700),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.terminal, size: 14, color: Colors.teal.shade800),
                        const SizedBox(width: 4),
                        Text(
                          'Log Console',
                          style: TextStyle(
                            color: Colors.teal.shade900,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ===============================================================
          // FUTUREBUILDER UNTUK DATA LIST POST
          // ===============================================================
          Expanded(
            child: FutureBuilder<List<Post>>(
              future: dataListPostMendatang,
              builder: (context, snapshot) {
                // KONDISI 1: SEDANG BUFFERING / LOADING
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: Colors.teal, strokeWidth: 3.5),
                            const SizedBox(height: 18),
                            const Text(
                              'Menghubungi Server...',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Mengambil 100 data post\n(Klik refresh #$jumlahKlikRefresh)',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                // KONDISI 2: ERROR JIKA KONEKSI MATI
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off, color: Colors.red, size: 50),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal Memuat Data:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: refreshData,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // KONDISI 3: SUKSES MENAMPILKAN LIST DATA
                if (snapshot.hasData) {
                  final List<Post> daftarPost = snapshot.data!;

                  return RefreshIndicator(
                    onRefresh: () async => refreshData(),
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      itemCount: daftarPost.length,
                      itemBuilder: (context, index) {
                        final post = daftarPost[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: 1.5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade50,
                              child: Text(
                                '${post.id}',
                                style: TextStyle(
                                  color: Colors.teal.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            title: Text(
                              post.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              post.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Post #${post.id}: ${post.title}'),
                                  content: SingleChildScrollView(
                                    child: Text(post.body, style: const TextStyle(height: 1.4)),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Tutup'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
