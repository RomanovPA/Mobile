import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// =======================================================================
// APLIKASI CRUD ALBUMS (FLUTTER + JSONPLACEHOLDER REST API)
// Resource: https://jsonplaceholder.typicode.com/albums
//
// Operasi CRUD:
// 1. [C] Create -> HTTP POST   ke /albums
// 2. [R] Read   -> HTTP GET    ke /albums
// 3. [U] Update -> HTTP PUT    ke /albums/{id}
// 4. [D] Delete -> HTTP DELETE ke /albums/{id}
// =======================================================================

// -----------------------------------------------------------------------
// 1. MODEL DATA ALBUM
// -----------------------------------------------------------------------
class Album {
  final int userId;
  final int id;
  final String title;

  const Album({
    required this.userId,
    required this.id,
    required this.title,
  });

  // Mengubah Map JSON menjadi objek Album
  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      userId: json['userId'] as int? ?? 1,
      id: json['id'] as int,
      title: json['title'] as String,
    );
  }

  // Mengubah objek Album menjadi Map JSON
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'id': id,
      'title': title,
    };
  }

  // Helper untuk membuat salinan objek dengan modifikasi nilai
  Album copyWith({int? userId, int? id, String? title}) {
    return Album(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      title: title ?? this.title,
    );
  }
}

// -----------------------------------------------------------------------
// 2. LAYANAN JARINGAN (HTTP SERVICE)
// -----------------------------------------------------------------------
class AlbumService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/albums';

  // [READ / GET] Mengambil semua album dari server
  static Future<List<Album>> getAlbums() async {
    print('========================================================');
    print('🌐 [DEBUG CRUD - GET] Mengambil daftar albums dari: $baseUrl');
    final waktuMulai = DateTime.now();
    print('⏰ [DEBUG CRUD - GET] Waktu mulai: ${waktuMulai.hour}:${waktuMulai.minute}:${waktuMulai.second}');

    final response = await http.get(Uri.parse(baseUrl));

    // Jeda simulasi 400ms agar animasi loading terlihat natural
    await Future.delayed(const Duration(milliseconds: 400));

    print('📥 [DEBUG CRUD - GET] Status Code: ${response.statusCode}');

    if (response.statusCode == 200) {
      final List<dynamic> dataJson = jsonDecode(response.body);
      final listAlbum = dataJson
          .map((item) => Album.fromJson(item as Map<String, dynamic>))
          .toList();
      print('✅ [DEBUG CRUD - GET] Sukses memuat ${listAlbum.length} albums!');
      print('========================================================\n');
      return listAlbum;
    } else {
      print('❌ [DEBUG CRUD - GET] Gagal mengambil data! Code: ${response.statusCode}');
      throw Exception('Gagal memuat daftar album dari server (Status: ${response.statusCode})');
    }
  }

  // [CREATE / POST] Mengirim album baru ke server
  static Future<Album> createAlbum(String title) async {
    print('========================================================');
    print('📤 [DEBUG CRUD - POST] Mengirim album baru: "$title"');

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'title': title,
        'userId': 1,
      }),
    );

    // Jeda visual 400ms
    await Future.delayed(const Duration(milliseconds: 400));

    print('📥 [DEBUG CRUD - POST] Status Code: ${response.statusCode}');

    // Status 201 = Created
    if (response.statusCode == 201) {
      final hasil = Album.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      print('✅ [DEBUG CRUD - POST] Berhasil dibuat dengan ID: ${hasil.id}');
      print('========================================================\n');
      return hasil;
    } else {
      print('❌ [DEBUG CRUD - POST] Gagal membuat album!');
      throw Exception('Gagal menambahkan album baru (Status: ${response.statusCode})');
    }
  }

  // [UPDATE / PUT] Mengubah judul album di server
  static Future<Album> updateAlbum(int id, String newTitle) async {
    print('========================================================');
    print('✏️ [DEBUG CRUD - PUT] Mengubah album #$id menjadi: "$newTitle"');

    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'id': id,
        'title': newTitle,
        'userId': 1,
      }),
    );

    // Jeda visual 400ms
    await Future.delayed(const Duration(milliseconds: 400));

    print('📥 [DEBUG CRUD - PUT] Status Code: ${response.statusCode}');

    // Status 200 = OK
    if (response.statusCode == 200) {
      final hasil = Album.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      print('✅ [DEBUG CRUD - PUT] Berhasil diperbarui: ${hasil.title}');
      print('========================================================\n');
      return hasil;
    } else {
      print('❌ [DEBUG CRUD - PUT] Gagal memperbarui album #$id!');
      throw Exception('Gagal mengubah album #$id (Status: ${response.statusCode})');
    }
  }

  // [DELETE / DELETE] Menghapus album dari server
  static Future<bool> deleteAlbum(int id) async {
    print('========================================================');
    print('🗑️ [DEBUG CRUD - DELETE] Menghapus album #$id...');

    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    // Jeda visual 400ms
    await Future.delayed(const Duration(milliseconds: 400));

    print('📥 [DEBUG CRUD - DELETE] Status Code: ${response.statusCode}');

    // Status 200 = OK
    if (response.statusCode == 200) {
      print('✅ [DEBUG CRUD - DELETE] Berhasil dihapus dari server!');
      print('========================================================\n');
      return true;
    } else {
      print('❌ [DEBUG CRUD - DELETE] Gagal menghapus album #$id!');
      throw Exception('Gagal menghapus album #$id (Status: ${response.statusCode})');
    }
  }
}

// -----------------------------------------------------------------------
// 3. MAIN ENTRY POINT & APP THEME
// -----------------------------------------------------------------------
void main() {
  runApp(const CrudAlbumsApp());
}

class CrudAlbumsApp extends StatelessWidget {
  const CrudAlbumsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Albums API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ),
      home: const HalamanUtamaAlbums(),
    );
  }
}

// -----------------------------------------------------------------------
// 4. HALAMAN UTAMA CRUD (STATEFUL WIDGET)
// -----------------------------------------------------------------------
class HalamanUtamaAlbums extends StatefulWidget {
  const HalamanUtamaAlbums({super.key});

  @override
  State<HalamanUtamaAlbums> createState() => _HalamanUtamaAlbumsState();
}

class _HalamanUtamaAlbumsState extends State<HalamanUtamaAlbums> {
  // State data utama
  List<Album> _daftarAlbum = [];
  bool _sedangLoading = true;
  String? _pesanError;

  // Catatan waktu refresh dan pencarian
  String _waktuSync = 'Belum pernah';
  final TextEditingController _searchController = TextEditingController();
  String _kataKunciCari = '';

  @override
  void initState() {
    super.initState();
    _muatDataAlbums();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Fungsi helper format waktu WIB
  void _perbaruiWaktu() {
    final now = DateTime.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    final detik = now.second.toString().padLeft(2, '0');
    _waktuSync = '$jam:$menit:$detik WIB';
  }

  // Menampilkan notifikasi SnackBar
  void _tampilkanSnackBar(String pesan, {Color warna = Colors.indigo}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: warna,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------------------------------------------------------------
  // [READ] Mengambil data album dari internet
  // ---------------------------------------------------------------------
  Future<void> _muatDataAlbums() async {
    setState(() {
      _sedangLoading = true;
      _pesanError = null;
    });

    try {
      final hasil = await AlbumService.getAlbums();
      setState(() {
        _daftarAlbum = hasil;
        _sedangLoading = false;
        _perbaruiWaktu();
      });
      _tampilkanSnackBar('Berhasil memuat ${_daftarAlbum.length} albums!', warna: Colors.indigo);
    } catch (e) {
      setState(() {
        _sedangLoading = false;
        _pesanError = e.toString();
      });
      _tampilkanSnackBar('Gagal memuat data: $e', warna: Colors.red.shade700);
    }
  }

  // ---------------------------------------------------------------------
  // [CREATE] Menampilkan Dialog Tambah Album
  // ---------------------------------------------------------------------
  void _tampilkanDialogTambah() {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.add_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Tambah Album Baru', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan judul album yang ingin dikirim ke server:',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Judul Album',
                hintText: 'Contoh: Lagu Favorit Untirta',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.album),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            icon: const Icon(Icons.cloud_upload),
            label: const Text('Simpan'),
            onPressed: () async {
              final judulBaru = titleController.text.trim();
              if (judulBaru.isEmpty) {
                _tampilkanSnackBar('Judul album tidak boleh kosong!', warna: Colors.orange.shade800);
                return;
              }

              Navigator.pop(dialogContext);
              _prosesTambahAlbum(judulBaru);
            },
          ),
        ],
      ),
    );
  }

  // Proses network Create
  Future<void> _prosesTambahAlbum(String title) async {
    _tampilkanSnackBar('Mengirim album baru ke server...', warna: Colors.blueGrey);

    try {
      final albumBaru = await AlbumService.createAlbum(title);
      setState(() {
        // Masukkan album baru di urutan paling atas
        _daftarAlbum.insert(0, albumBaru);
        _perbaruiWaktu();
      });
      _tampilkanSnackBar(
        '✅ [CREATE] Album #${albumBaru.id} "${albumBaru.title}" berhasil dibuat!',
        warna: Colors.green.shade700,
      );
    } catch (e) {
      _tampilkanSnackBar('❌ Gagal membuat album: $e', warna: Colors.red.shade700);
    }
  }

  // ---------------------------------------------------------------------
  // [UPDATE] Menampilkan Dialog Edit Album
  // ---------------------------------------------------------------------
  void _tampilkanDialogEdit(Album album) {
    final titleController = TextEditingController(text: album.title);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.edit, color: Colors.blue),
            const SizedBox(width: 8),
            Text('Edit Album #${album.id}', style: const TextStyle(fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ubah judul untuk album ID #${album.id}:',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Judul Baru',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            icon: const Icon(Icons.save),
            label: const Text('Perbarui'),
            onPressed: () async {
              final judulUbah = titleController.text.trim();
              if (judulUbah.isEmpty) {
                _tampilkanSnackBar('Judul album tidak boleh kosong!', warna: Colors.orange.shade800);
                return;
              }

              Navigator.pop(dialogContext);
              _prosesUpdateAlbum(album.id, judulUbah);
            },
          ),
        ],
      ),
    );
  }

  // Proses network Update
  Future<void> _prosesUpdateAlbum(int id, String newTitle) async {
    _tampilkanSnackBar('Memperbarui album #$id di server...', warna: Colors.blueGrey);

    try {
      final albumTerupdate = await AlbumService.updateAlbum(id, newTitle);
      setState(() {
        final index = _daftarAlbum.indexWhere((item) => item.id == id);
        if (index != -1) {
          _daftarAlbum[index] = albumTerupdate;
        }
        _perbaruiWaktu();
      });
      _tampilkanSnackBar(
        '✏️ [UPDATE] Album #$id berhasil diubah menjadi "${albumTerupdate.title}"',
        warna: Colors.blue.shade700,
      );
    } catch (e) {
      _tampilkanSnackBar('❌ Gagal memperbarui album: $e', warna: Colors.red.shade700);
    }
  }

  // ---------------------------------------------------------------------
  // [DELETE] Menampilkan Dialog Konfirmasi Hapus
  // ---------------------------------------------------------------------
  void _tampilkanDialogHapus(Album album) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Konfirmasi Hapus'),
          ],
        ),
        content: Text(
          'Yakin ingin menghapus Album #${album.id}?\n\n"${album.title}"',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            icon: const Icon(Icons.delete_forever),
            label: const Text('Ya, Hapus'),
            onPressed: () {
              Navigator.pop(dialogContext);
              _prosesHapusAlbum(album.id, album.title);
            },
          ),
        ],
      ),
    );
  }

  // Proses network Delete
  Future<void> _prosesHapusAlbum(int id, String title) async {
    _tampilkanSnackBar('Menghapus album #$id dari server...', warna: Colors.blueGrey);

    try {
      await AlbumService.deleteAlbum(id);
      setState(() {
        _daftarAlbum.removeWhere((item) => item.id == id);
        _perbaruiWaktu();
      });
      _tampilkanSnackBar(
        '🗑️ [DELETE] Album #$id "$title" berhasil dihapus!',
        warna: Colors.deepOrange.shade800,
      );
    } catch (e) {
      _tampilkanSnackBar('❌ Gagal menghapus album: $e', warna: Colors.red.shade700);
    }
  }

  // ---------------------------------------------------------------------
  // 5. BUILD METHOD
  // ---------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // Filter list berdasarkan kata kunci pencarian
    final daftarTampil = _kataKunciCari.isEmpty
        ? _daftarAlbum
        : _daftarAlbum
            .where((a) =>
                a.title.toLowerCase().contains(_kataKunciCari.toLowerCase()) ||
                a.id.toString().contains(_kataKunciCari))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CRUD Albums API',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Sync: $_waktuSync | Total: ${_daftarAlbum.length} Album',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh dari Server',
            onPressed: _muatDataAlbums,
          ),
        ],
      ),

      // Tombol Mengambang (FAB) untuk Tambah Album [CREATE]
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanDialogTambah,
        backgroundColor: Colors.green.shade600,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Album'),
      ),

      body: Column(
        children: [
          // Bar Pencarian Cepat
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.indigo.shade50,
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _kataKunciCari = val;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan judul atau ID album...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _kataKunciCari.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _kataKunciCari = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Area Konten Utama
          Expanded(
            child: _buildBody(daftarTampil),
          ),
        ],
      ),
    );
  }

  // Helper tampilan body
  Widget _buildBody(List<Album> listTampil) {
    // 1. Kondisi Loading Awal
    if (_sedangLoading) {
      return Center(
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(strokeWidth: 3, color: Colors.indigo),
                SizedBox(height: 16),
                Text(
                  'Menghubungi Server...',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 6),
                Text(
                  'Mengambil 100 data album dari JSONPlaceholder',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. Kondisi Terjadi Error
    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.red, size: 54),
              const SizedBox(height: 12),
              const Text(
                'Gagal Terhubung ke API!',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 6),
              Text(
                _pesanError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _muatDataAlbums,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. Kondisi Data Kosong
    if (listTampil.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.album_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _kataKunciCari.isNotEmpty ? 'Album tidak ditemukan' : 'Belum ada data album',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            if (_kataKunciCari.isEmpty)
              ElevatedButton.icon(
                onPressed: _tampilkanDialogTambah,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Album Sekarang'),
              ),
          ],
        ),
      );
    }

    // 4. Kondisi Sukses: Tampilkan ListView
    return RefreshIndicator(
      onRefresh: _muatDataAlbums,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: listTampil.length,
        itemBuilder: (context, index) {
          final album = listTampil[index];

          return Card(
            child: ListTile(
              // ID Lingkaran
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.shade100,
                child: Text(
                  '${album.id}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade900,
                    fontSize: 12,
                  ),
                ),
              ),

              // Judul Album
              title: Text(
                album.title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),

              // Subtitle User ID
              subtitle: Text(
                'User ID: ${album.userId}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),

              // Tombol Aksi: Edit [U] & Hapus [D]
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tombol EDIT
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                    tooltip: 'Edit Album',
                    onPressed: () => _tampilkanDialogEdit(album),
                  ),

                  // Tombol HAPUS
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    tooltip: 'Hapus Album',
                    onPressed: () => _tampilkanDialogHapus(album),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
