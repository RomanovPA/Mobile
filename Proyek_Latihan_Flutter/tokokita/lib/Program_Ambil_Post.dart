import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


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

// 2. FUNGSI UNTUK MENGAMBIL SELURUH LIST POST (HTTP GET)
Future<List<Post>> ambilSemuaPost() async {
  // [DEBUG LOG]: Tampil di terminal / console untuk membuktikan request jalan
  final waktuMulai = DateTime.now();
  print('========================================================');
  print('🌐 [DEBUG NETWORK] Mengirim HTTP GET ke https://jsonplaceholder.typicode.com/posts...');
  print('⏰ [DEBUG NETWORK] Waktu mulai: ${waktuMulai.hour}:${waktuMulai.minute}:${waktuMulai.second}');

  final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
  final respon = await http.get(url);

  // Berikan sedikit jeda visual (600ms) agar animasi buffering terlihat jelas oleh mata manusia
  await Future.delayed(const Duration(milliseconds: 600));

  print('📥 [DEBUG NETWORK] Respon diterima! Status Code: ${respon.statusCode}');

  // Status 200 = Berhasil
  if (respon.statusCode == 200) {
    final List<dynamic> dataJson = jsonDecode(respon.body);
    final hasilList = dataJson
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();

    print('✅ [DEBUG NETWORK] Berhasil mengubah JSON menjadi ${hasilList.length} objek Post!');
    print('========================================================\n');
    return hasilList;
  } else {
    print('❌ [DEBUG NETWORK] Gagal memuat data! Status: ${respon.statusCode}');
    throw Exception('Gagal mengambil list post! Kode: ${respon.statusCode}');
  }
}

// 3. MAIN APPLICATION
void main() {
  runApp(const AplikasiAmbilPost());
}

class AplikasiAmbilPost extends StatelessWidget {
  const AplikasiAmbilPost({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fetch List of Posts',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HalamanListPost(),
    );
  }
}

// 4. HALAMAN UTAMA DENGAN INDIKATOR BUFFERING & REFRESH VISUAL
class HalamanListPost extends StatefulWidget {
  const HalamanListPost({super.key});

  @override
  State<HalamanListPost> createState() => _HalamanListPostState();
}

class _HalamanListPostState extends State<HalamanListPost> {
  late Future<List<Post>> dataListPostMendatang;
  
  // Catatan waktu agar kamu bisa melihat detiknya berubah setiap kali refresh!
  String waktuTerakhirRefresh = 'Baru saja';
  int jumlahKlikRefresh = 0;

  @override
  void initState() {
    super.initState();
    _perbaruiWaktu();
    dataListPostMendatang = ambilSemuaPost();
  }

  void _perbaruiWaktu() {
    final now = DateTime.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    final detik = now.second.toString().padLeft(2, '0');
    waktuTerakhirRefresh = '$jam:$menit:$detik WIB';
  }

  // Fungsi refresh dengan notifikasi SnackBar
  void refreshData() {
    jumlahKlikRefresh++;
    _perbaruiWaktu();

    // Munculkan notifikasi pop-up di bawah layar bahwa proses refresh sedang berjalan
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text('Memuat ulang dari server... (#$jumlahKlikRefresh pada $waktuTerakhirRefresh)'),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.teal.shade800,
      ),
    );

    setState(() {
      dataListPostMendatang = ambilSemuaPost();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Post Internet (List)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(
              'Terakhir refresh: $waktuTerakhirRefresh (Klik: #$jumlahKlikRefresh)',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Klik untuk Refresh Data',
            onPressed: refreshData,
          ),
        ],
      ),
      body: FutureBuilder<List<Post>>(
        future: dataListPostMendatang,
        builder: (context, snapshot) {
          // ===============================================================
          // KONDISI 1: SEDANG BUFFERING / LOADING (TAMPILKAN SPINNER & PROGRESS BAR)
          // ===============================================================
          final sedangLoading = snapshot.connectionState == ConnectionState.waiting;

          if (sedangLoading) {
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

          // ===============================================================
          // KONDISI 2: JIKA TERJADI ERROR (WIFI MATI / SERVER DOWN)
          // ===============================================================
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

          // ===============================================================
          // KONDISI 3: BERHASIL! (MENAMPILKAN 100 DATA POST)
          // ===============================================================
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
    );
  }
}
