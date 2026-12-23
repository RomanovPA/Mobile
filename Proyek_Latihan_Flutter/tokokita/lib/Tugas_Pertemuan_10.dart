import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

// MODEL ORDER FIRESTORE (KOLEKSI: 'orders')

class FirestoreOrder {
  final String id;
  final String uid;
  final String emailPemesan;
  final String daftarItem;
  final double totalHarga;
  final String tanggal;
  final String status;

  const FirestoreOrder({
    required this.id,
    required this.uid,
    required this.emailPemesan,
    required this.daftarItem,
    required this.totalHarga,
    required this.tanggal,
    required this.status,
  });

  FirestoreOrder copyWith({String? status}) {
    return FirestoreOrder(
      id: id,
      uid: uid,
      emailPemesan: emailPemesan,
      daftarItem: daftarItem,
      totalHarga: totalHarga,
      tanggal: tanggal,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'emailPemesan': emailPemesan,
      'daftarItem': daftarItem,
      'totalHarga': totalHarga,
      'tanggal': tanggal,
      'status': status,
    };
  }
}

// SERVICE AUTH & FIRESTORE STREAM (REAL FIREBASE + MODE SIMULASI AMAN)

class TokoKitaCloudService {
  TokoKitaCloudService._internal();
  static final TokoKitaCloudService instance = TokoKitaCloudService._internal();

  bool get apakahFirebaseSiap => Firebase.apps.isNotEmpty;

  final Map<String, String> _akunLokal = {
    'mahasiswa@untirta.ac.id': '123456',
    'pembeli2@tokokita.id': '123456',
  };

  String? _activeUid;
  String? _activeEmail;

  // Stream real-time untuk koleksi 'orders' (meniru snapshots() Cloud Firestore)
  final StreamController<List<FirestoreOrder>> _ordersController =
      StreamController<List<FirestoreOrder>>.broadcast();

  final List<FirestoreOrder> _cloudOrders = [
    const FirestoreOrder(
      id: 'ord_001',
      uid: 'uid_mahasiswa_untirta',
      emailPemesan: 'mahasiswa@untirta.ac.id',
      daftarItem: 'Laptop Stand Aluminium (1x), Mouse Wireless (1x)',
      totalHarga: 315000,
      tanggal: '2026-12-16 09:00',
      status: 'Diproses',
    ),
    const FirestoreOrder(
      id: 'ord_002',
      uid: 'uid_pembeli2_tokokita',
      emailPemesan: 'pembeli2@tokokita.id',
      daftarItem: 'Tas Ransel Waterproof (1x)',
      totalHarga: 245000,
      tanggal: '2026-12-16 11:20',
      status: 'Selesai',
    ),
  ];

  String? get currentUid =>
      apakahFirebaseSiap ? FirebaseAuth.instance.currentUser?.uid : _activeUid;

  String? get currentEmail =>
      apakahFirebaseSiap ? FirebaseAuth.instance.currentUser?.email : _activeEmail;

  Future<void> daftar({required String email, required String password}) async {
    if (apakahFirebaseSiap) {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return;
    }

    if (_akunLokal.containsKey(email)) {
      throw Exception('Email "$email" sudah terdaftar!');
    }
    _akunLokal[email] = password;
    _activeEmail = email;
    _activeUid = 'uid_${email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
  }

  Future<void> masuk({required String email, required String password}) async {
    if (apakahFirebaseSiap) {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return;
    }

    if (!_akunLokal.containsKey(email)) {
      throw Exception('Akun "$email" belum terdaftar.');
    }
    if (_akunLokal[email] != password) {
      throw Exception('Password salah!');
    }
    _activeEmail = email;
    _activeUid = email == 'mahasiswa@untirta.ac.id'
        ? 'uid_mahasiswa_untirta'
        : email == 'pembeli2@tokokita.id'
            ? 'uid_pembeli2_tokokita'
            : 'uid_${email.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';
  }

  Future<void> keluar() async {
    if (apakahFirebaseSiap) {
      await FirebaseAuth.instance.signOut();
    }
    _activeUid = null;
    _activeEmail = null;
  }

  // Stream khusus pesanan milik uid yang login (.where('uid', isEqualTo: uid).snapshots())
  Stream<List<FirestoreOrder>> streamPesananSaya(String uid) async* {
    yield _cloudOrders.where((o) => o.uid == uid).toList();
    yield* _ordersController.stream.map(
      (semua) => semua.where((o) => o.uid == uid).toList(),
    );
  }

  Future<void> tambahOrderCloud({
    required String daftarItem,
    required double totalHarga,
  }) async {
    final uid = currentUid ?? 'guest_uid';
    final email = currentEmail ?? 'guest@tokokita.id';
    final now = DateTime.now();
    final tgl =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final order = FirestoreOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch % 10000}',
      uid: uid,
      emailPemesan: email,
      daftarItem: daftarItem,
      totalHarga: totalHarga,
      tanggal: tgl,
      status: 'Diproses',
    );
    _cloudOrders.insert(0, order);
    _ordersController.add(List<FirestoreOrder>.from(_cloudOrders));
  }

  Future<void> updateStatusCloud(String orderId, String statusBaru) async {
    final idx = _cloudOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _cloudOrders[idx] = _cloudOrders[idx].copyWith(status: statusBaru);
      _ordersController.add(List<FirestoreOrder>.from(_cloudOrders));
    }
  }
}

// HALAMAN PERTEMUAN 10 (AUTH SCREEN & MAINPAGE TOKO KITA)

class Pertemuan10FirebasePage extends StatefulWidget {
  const Pertemuan10FirebasePage({super.key});

  @override
  State<Pertemuan10FirebasePage> createState() => _Pertemuan10FirebasePageState();
}

class _Pertemuan10FirebasePageState extends State<Pertemuan10FirebasePage> {
  final _cloud = TokoKitaCloudService.instance;

  bool _sudahLogin = false;

  @override
  void initState() {
    super.initState();
    _sudahLogin = _cloud.currentUid != null;
  }

  void _refreshLoginState() {
    setState(() {
      _sudahLogin = _cloud.currentUid != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_sudahLogin && _cloud.currentUid != null) {
      return _MainPageTokoKitaCloud(
        uid: _cloud.currentUid!,
        email: _cloud.currentEmail ?? 'pengguna@tokokita.id',
        onLogout: () async {
          await _cloud.keluar();
          _refreshLoginState();
        },
      );
    }

    return _AuthScreenPertemuan10(
      onLoginBerhasil: _refreshLoginState,
    );
  }
}

class _AuthScreenPertemuan10 extends StatefulWidget {
  final VoidCallback onLoginBerhasil;

  const _AuthScreenPertemuan10({required this.onLoginBerhasil});

  @override
  State<_AuthScreenPertemuan10> createState() => _AuthScreenPertemuan10State();
}

class _AuthScreenPertemuan10State extends State<_AuthScreenPertemuan10> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'mahasiswa@untirta.ac.id');
  final _passCtrl = TextEditingController(text: '123456');
  bool _modeDaftar = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_modeDaftar) {
        await TokoKitaCloudService.instance.daftar(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
      } else {
        await TokoKitaCloudService.instance.masuk(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
      }
      widget.onLoginBerhasil();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pakaiRealFirebase = TokoKitaCloudService.instance.apakahFirebaseSiap;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pertemuan 10: Firebase Auth'),
        backgroundColor: Colors.deepOrange.shade700,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pakaiRealFirebase ? Colors.green.shade50 : Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: pakaiRealFirebase ? Colors.green : Colors.amber.shade700,
                      ),
                    ),
                    child: Text(
                      pakaiRealFirebase
                          ? 'Firebase aktif! Login menggunakan FirebaseAuth sungguhan.'
                          : 'Mode Praktikum Lokal: FirebaseAuth & Firestore disimulasikan reaktif (akun uji: mahasiswa@untirta.ac.id / pembeli2@tokokita.id, pass: 123456).',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Icon(
                    _modeDaftar ? Icons.person_add : Icons.cloud_done,
                    size: 56,
                    color: Colors.deepOrange.shade700,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _modeDaftar ? 'Daftar Akun TokoKita' : 'Login TokoKita Cloud',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                      if (!v.contains('@') || !v.contains('.')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password wajib diisi';
                      if (v.length < 6) return 'Password minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(_modeDaftar ? 'Daftar & Masuk' : 'Masuk Sekarang'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _modeDaftar = !_modeDaftar),
                    child: Text(_modeDaftar
                        ? 'Sudah punya akun? Masuk di sini'
                        : 'Belum punya akun? Daftar akun baru'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MainPageTokoKitaCloud extends StatefulWidget {
  final String uid;
  final String email;
  final Future<void> Function() onLogout;

  const _MainPageTokoKitaCloud({
    required this.uid,
    required this.email,
    required this.onLogout,
  });

  @override
  State<_MainPageTokoKitaCloud> createState() => _MainPageTokoKitaCloudState();
}

class _MainPageTokoKitaCloudState extends State<_MainPageTokoKitaCloud> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.deepOrange.shade50,
            child: ListTile(
              leading: const Icon(Icons.shopping_bag, color: Colors.deepOrange),
              title: const Text('Checkout Cepat ke Cloud Firestore'),
              subtitle: const Text('Pesanan tersimpan dengan UID akun yang sedang login.'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange.shade700,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await TokoKitaCloudService.instance.tambahOrderCloud(
                    daftarItem: 'Keyboard Mechanical RGB (1x)',
                    totalHarga: 475000,
                  );
                  if (!mounted) return;
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Order baru dikirim ke koleksi orders (per UID)!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  setState(() => _tab = 1);
                },
                child: const Text('Checkout'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline, color: Colors.blue),
              title: Text('Isolasi Data per Akun'),
              subtitle: Text('Coba logout lalu masuk sebagai pembeli2@tokokita.id untuk melihat riwayat pesanan yang terpisah per UID.'),
            ),
          ),
        ],
      ),

      StreamBuilder<List<FirestoreOrder>>(
        stream: TokoKitaCloudService.instance.streamPesananSaya(widget.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snapshot.data!;
          if (orders.isEmpty) {
            return const Center(child: Text('Belum ada pesanan untuk akun ini.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final ord = orders[index];
              final selesai = ord.status == 'Selesai';
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    'Order #${ord.id} (${ord.status})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${ord.daftarItem}\nUID: ${ord.uid} | Rp ${ord.totalHarga.toStringAsFixed(0)}'),
                  isThreeLine: true,
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selesai ? Colors.grey.shade200 : Colors.green,
                      foregroundColor: selesai ? Colors.black87 : Colors.white,
                    ),
                    onPressed: () {
                      final statusBaru = selesai ? 'Diproses' : 'Selesai';
                      TokoKitaCloudService.instance.updateStatusCloud(ord.id, statusBaru);
                    },
                    child: Text(selesai ? 'Ulang' : 'Selesai'),
                  ),
                ),
              );
            },
          );
        },
      ),

      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepOrange.shade100,
                  child: Text(widget.email[0].toUpperCase()),
                ),
                title: Text(widget.email, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('UID: ${widget.uid}'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Logout dari Akun Firebase'),
              onPressed: widget.onLogout,
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TokoKita Cloud', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text(widget.email, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        backgroundColor: Colors.deepOrange.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        selectedItemColor: Colors.deepOrange.shade700,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Belanja'),
          BottomNavigationBarItem(icon: Icon(Icons.cloud_sync), label: 'Riwayat Stream'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
