import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'carousel_ibukota.dart';
import 'firebase_options.dart';

// =======================================================================
// APLIKASI AUTENTIKASI FLUTTER + FIREBASE AUTH (GOOGLE & EMAIL/PASSWORD)
// Fitur:
// 1. Login dengan Google (Popup / Redirect ke Login Firebase Asli)
// 2. Register & Login dengan Email/Password
// 3. Lupa Password (Kirim Email Reset Password)
// 4. Auth State Gate (StreamBuilder otomatis pindah ke Dashboard jika login)
// 5. Dashboard Pengguna (Foto Profil Google, Nama, Email, UID, & Logout)
// =======================================================================

bool _apakahPlatformMobileAppleAtauAndroid() {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

bool _masihPakaiConfigDemo() {
  return DefaultFirebaseOptions.currentPlatform.projectId == 'demo-auth-project';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseBerhasil = false;
  String? errorInisialisasi;

  try {
    // 1. Inisialisasi Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 2. Inisialisasi GoogleSignIn khusus Android/iOS/macOS
    // (Di Web dilewati agar tidak hang/blank karena Web memakai signInWithPopup/Redirect Firebase)
    if (_apakahPlatformMobileAppleAtauAndroid()) {
      await GoogleSignIn.instance.initialize();
    }

    // 3. Cek apakah baru kembali dari proses signInWithRedirect di Web
    if (kIsWeb) {
      try {
        await FirebaseAuth.instance.getRedirectResult();
      } catch (e) {
        print('⚠️ [FIREBASE REDIRECT] Catatan hasil redirect: $e');
      }
    }

    firebaseBerhasil = true;
    print('✅ [FIREBASE] Berhasil inisialisasi Firebase!');
  } catch (e) {
    errorInisialisasi = e.toString();
    print('⚠️ [FIREBASE] Catatan Inisialisasi: $e');
  }

  runApp(AplikasiFirebaseAuth(
    firebaseTersambung: firebaseBerhasil,
    pesanInisialisasi: errorInisialisasi,
  ));
}

class AplikasiFirebaseAuth extends StatelessWidget {
  final bool firebaseTersambung;
  final String? pesanInisialisasi;

  const AplikasiFirebaseAuth({
    super.key,
    required this.firebaseTersambung,
    this.pesanInisialisasi,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Firebase Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: firebaseTersambung
          ? const GerbangAutentikasi()
          : LayarPanduanSetupFirebase(pesanError: pesanInisialisasi),
    );
  }
}

// -----------------------------------------------------------------------
// 1. GERBANG AUTENTIKASI (AUTH GATE - STREAM BUILDER)
// Otomatis mendeteksi apakah pengguna sedang login atau belum!
// -----------------------------------------------------------------------
class GerbangAutentikasi extends StatelessWidget {
  const GerbangAutentikasi({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Jika sudah login, langsung routing ke halaman Carousel Ibukota Dunia
        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          return HalamanCarouselIbukota(
            user: user,
            onLogout: LayananAuth.keluarAkun,
            onBukaProfil: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LayarDashboard(user: user),
                ),
              );
            },
          );
        }

        // Jika belum login, tampilkan Layar Login / Register
        return const LayarFormAuth();
      },
    );
  }
}

// -----------------------------------------------------------------------
// 2. LAYANAN FIREBASE AUTH (GOOGLE SIGN-IN + EMAIL/PASSWORD)
// -----------------------------------------------------------------------
class LayananAuth {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // [GOOGLE SIGN-IN - POPUP / NATIVE]
  // Di Web: membuka popup halaman login Firebase + Google asli
  // Di Android/iOS: membuka dialog pemilih akun Google asli
  static Future<UserCredential> masukDenganGoogle({bool pakaiRedirectWeb = false}) async {
    print('========================================================');
    print('🔵 [FIREBASE AUTH - GOOGLE] Memulai login dengan Google...');

    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      if (pakaiRedirectWeb) {
        // Mengalihkan (redirect) tab browser ke halaman auth Firebase (*.firebaseapp.com/__/auth/handler)
        await _auth.signInWithRedirect(googleProvider);
        return await _auth.getRedirectResult();
      } else {
        // Membuka popup resmi Firebase Auth + Google
        final hasil = await _auth.signInWithPopup(googleProvider);
        print('✅ [FIREBASE AUTH - GOOGLE] Berhasil masuk! UID: ${hasil.user?.uid}');
        print('========================================================\n');
        return hasil;
      }
    } else if (_apakahPlatformMobileAppleAtauAndroid()) {
      // Android / iOS menggunakan package google_sign_in v7+
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final hasil = await _auth.signInWithCredential(credential);
      print('✅ [FIREBASE AUTH - GOOGLE] Berhasil masuk! UID: ${hasil.user?.uid}');
      print('========================================================\n');
      return hasil;
    } else {
      throw FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'Login Google Firebase tidak didukung langsung di Desktop Windows. Silakan jalankan di Chrome (-d chrome) atau Android.',
      );
    }
  }

  // [REGISTER] Mendaftar akun baru dengan Email & Password
  static Future<UserCredential> daftarAkun({
    required String email,
    required String password,
  }) async {
    print('========================================================');
    print('📝 [FIREBASE AUTH - REGISTER] Mendaftarkan email: $email');
    final hasil = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    print('✅ [FIREBASE AUTH - REGISTER] Berhasil! UID: ${hasil.user?.uid}');
    print('========================================================\n');
    return hasil;
  }

  // [LOGIN] Masuk dengan Email & Password
  static Future<UserCredential> masukAkun({
    required String email,
    required String password,
  }) async {
    print('========================================================');
    print('🔐 [FIREBASE AUTH - LOGIN] Mencoba login email: $email');
    final hasil = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    print('✅ [FIREBASE AUTH - LOGIN] Berhasil masuk! UID: ${hasil.user?.uid}');
    print('========================================================\n');
    return hasil;
  }

  // [LOGOUT] Keluar dari akun Firebase & Google
  static Future<void> keluarAkun() async {
    print('🚪 [FIREBASE AUTH - LOGOUT] Pengguna keluar');
    if (_apakahPlatformMobileAppleAtauAndroid()) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  // [RESET PASSWORD] Kirim link reset password ke email
  static Future<void> resetPassword(String email) async {
    print('✉️ [FIREBASE AUTH - RESET] Mengirim email reset ke: $email');
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Menerjemahkan kode error Firebase ke Bahasa Indonesia
  static String terjemahkanError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Akun dengan email ini belum terdaftar.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Password salah atau email tidak cocok.';
      case 'email-already-in-use':
        return 'Email ini sudah digunakan oleh akun lain.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan oleh administrator.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Silakan coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Provider login (Google / Email) belum diaktifkan di Firebase Console!';
      case 'unauthorized-domain':
        return 'Domain localhost belum diizinkan di Firebase Console (Authentication > Settings > Authorized domains).';
      case 'popup-closed-by-user':
        return 'Jendela login Google ditutup sebelum selesai.';
      case 'invalid-api-key':
        return 'API Key Firebase masih dummy/salah! Jalankan "flutterfire configure" atau isi lib/firebase_options.dart dengan project Firebase kamu.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi (${e.code})';
    }
  }
}

// -----------------------------------------------------------------------
// 3. LAYAR FORM AUTH (GOOGLE SIGN-IN + EMAIL/PASSWORD)
// -----------------------------------------------------------------------
class LayarFormAuth extends StatefulWidget {
  const LayarFormAuth({super.key});

  @override
  State<LayarFormAuth> createState() => _LayarFormAuthState();
}

class _LayarFormAuthState extends State<LayarFormAuth> {
  // Mode Email: true = Login, false = Register
  bool _modeLogin = true;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController();

  bool _sembunyikanPassword = true;
  bool _sedangMemproses = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _konfirmasiPasswordController.dispose();
    super.dispose();
  }

  void _tampilkanSnackBar(String pesan, {Color warna = Colors.deepPurple}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: warna,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Eksekusi Login Google
  Future<void> _loginGoogle({bool pakaiRedirectWeb = false}) async {
    if (_masihPakaiConfigDemo()) {
      _tampilkanSnackBar(
        'Project masih memakai config demo! Hubungkan ke Firebase asli dulu lewat "flutterfire configure".',
        warna: Colors.orange.shade900,
      );
      return;
    }

    setState(() => _sedangMemproses = true);

    try {
      await LayananAuth.masukDenganGoogle(pakaiRedirectWeb: pakaiRedirectWeb);
      _tampilkanSnackBar('Berhasil login dengan Google!', warna: Colors.green.shade700);
    } on FirebaseAuthException catch (e) {
      _tampilkanSnackBar(LayananAuth.terjemahkanError(e), warna: Colors.red.shade700);
    } catch (e) {
      _tampilkanSnackBar('Gagal login Google: $e', warna: Colors.red.shade700);
    } finally {
      if (mounted) {
        setState(() => _sedangMemproses = false);
      }
    }
  }

  // Eksekusi Submit Email / Password
  Future<void> _submitFormEmail() async {
    if (!_formKey.currentState!.validate()) return;

    if (_masihPakaiConfigDemo()) {
      _tampilkanSnackBar(
        'Project masih memakai config demo! Hubungkan ke Firebase asli dulu lewat "flutterfire configure".',
        warna: Colors.orange.shade900,
      );
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _sedangMemproses = true);

    try {
      if (_modeLogin) {
        await LayananAuth.masukAkun(email: email, password: password);
        _tampilkanSnackBar('Selamat datang kembali!', warna: Colors.green.shade700);
      } else {
        await LayananAuth.daftarAkun(email: email, password: password);
        _tampilkanSnackBar('Pendaftaran berhasil! Akun Anda siap digunakan.', warna: Colors.green.shade700);
      }
    } on FirebaseAuthException catch (e) {
      _tampilkanSnackBar(LayananAuth.terjemahkanError(e), warna: Colors.red.shade700);
    } catch (e) {
      _tampilkanSnackBar('Terjadi error: $e', warna: Colors.red.shade700);
    } finally {
      if (mounted) {
        setState(() => _sedangMemproses = false);
      }
    }
  }

  // Dialog Reset Password
  void _tampilkanDialogLupaPassword() {
    final resetController = TextEditingController(text: _emailController.text);

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Masukkan email Anda. Kami akan mengirimkan tautan untuk mengatur ulang password.',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: resetController,
              decoration: const InputDecoration(
                labelText: 'Alamat Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final targetEmail = resetController.text.trim();
              if (targetEmail.isEmpty) {
                _tampilkanSnackBar('Silakan isi email Anda!', warna: Colors.orange.shade800);
                return;
              }
              Navigator.pop(dialogCtx);
              try {
                await LayananAuth.resetPassword(targetEmail);
                _tampilkanSnackBar('Tautan reset password dikirim ke $targetEmail', warna: Colors.green.shade700);
              } on FirebaseAuthException catch (e) {
                _tampilkanSnackBar(LayananAuth.terjemahkanError(e), warna: Colors.red.shade700);
              }
            },
            child: const Text('Kirim Link'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnaUtama = Theme.of(context).colorScheme.primary;
    final configMasihDemo = _masihPakaiConfigDemo();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Peringatan jika firebase_options.dart masih dummy
                    if (configMasihDemo)
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          border: Border.all(color: Colors.amber.shade700),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Config Firebase masih pakai data contoh (demo-auth-project). Jalankan "flutterfire configure" agar login Google me-redirect ke Firebase project asli kamu.',
                                style: TextStyle(fontSize: 12, height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Logo / Ikon Firebase
                    Icon(
                      _modeLogin ? Icons.lock_person_rounded : Icons.person_add_rounded,
                      size: 64,
                      color: warnaUtama,
                    ),
                    const SizedBox(height: 12),

                    // Judul Layar
                    Text(
                      _modeLogin ? 'Selamat Datang' : 'Buat Akun Baru',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Masuk dengan Akun Google Firebase atau Email',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 24),

                    // -------------------------------------------------------
                    // TOMBOL UTAMA: LOGIN DENGAN GOOGLE (REDIRECT / POPUP)
                    // -------------------------------------------------------
                    ElevatedButton.icon(
                      onPressed: _sedangMemproses ? null : () => _loginGoogle(pakaiRedirectWeb: false),
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text(
                        'Masuk dengan Google',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        elevation: 2,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    // Tombol khusus Redirect Penuh (hanya di Browser Web)
                    if (kIsWeb) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _sedangMemproses ? null : () => _loginGoogle(pakaiRedirectWeb: true),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Masuk dengan Google (Redirect Halaman)'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Pembatas "atau"
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'atau dengan Email',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Field 1: Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Email',
                        hintText: 'nama@domain.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Email tidak boleh kosong';
                        }
                        if (!val.contains('@') || !val.contains('.')) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Field 2: Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _sembunyikanPassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Minimal 6 karakter',
                        prefixIcon: const Icon(Icons.key_outlined),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _sembunyikanPassword ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _sembunyikanPassword = !_sembunyikanPassword;
                            });
                          },
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Password tidak boleh kosong';
                        }
                        if (val.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Field 3: Konfirmasi Password (Hanya muncul saat mode Register)
                    if (!_modeLogin) ...[
                      TextFormField(
                        controller: _konfirmasiPasswordController,
                        obscureText: _sembunyikanPassword,
                        decoration: const InputDecoration(
                          labelText: 'Konfirmasi Password',
                          hintText: 'Ulangi password di atas',
                          prefixIcon: Icon(Icons.check_circle_outline),
                        ),
                        validator: (val) {
                          if (val != _passwordController.text) {
                            return 'Konfirmasi password tidak cocok!';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Tombol Lupa Password
                    if (_modeLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _tampilkanDialogLupaPassword,
                          child: const Text('Lupa Password?'),
                        ),
                      ),

                    const SizedBox(height: 8),

                    // Tombol Submit Email/Password
                    ElevatedButton(
                      onPressed: _sedangMemproses ? null : _submitFormEmail,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: warnaUtama,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _sedangMemproses
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              _modeLogin ? 'Masuk dengan Email' : 'Daftar Sekarang',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                    ),

                    const SizedBox(height: 16),

                    // Switch Mode (Pindah antara Login dan Register)
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_modeLogin ? 'Belum punya akun?' : 'Sudah punya akun?'),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _modeLogin = !_modeLogin;
                              _formKey.currentState?.reset();
                            });
                          },
                          child: Text(
                            _modeLogin ? 'Daftar di sini' : 'Masuk di sini',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------
// 4. LAYAR DASHBOARD SETELAH BERHASIL LOGIN
// -----------------------------------------------------------------------
class LayarDashboard extends StatelessWidget {
  final User user;

  const LayarDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final nama = user.displayName;
    final email = user.email ?? 'Tidak ada email';
    final fotoUrl = user.photoURL;
    final uid = user.uid;
    final provider = user.providerData.isNotEmpty
        ? user.providerData.map((p) => p.providerId).join(', ')
        : 'firebase';
    final inisial = (nama != null && nama.isNotEmpty)
        ? nama[0].toUpperCase()
        : (email.isNotEmpty ? email[0].toUpperCase() : 'U');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Akun', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () => LayananAuth.keluarAkun(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // Kartu Profil Pengguna
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Foto Profil Google atau Avatar Inisial
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: Colors.deepPurple.shade100,
                          backgroundImage: fotoUrl != null ? NetworkImage(fotoUrl) : null,
                          child: fotoUrl == null
                              ? Text(
                                  inisial,
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepPurple.shade900,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Nama Lengkap (jika login via Google)
                        if (nama != null && nama.isNotEmpty) ...[
                          Text(
                            nama,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                        ],

                        // Email Pengguna
                        Text(
                          email,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: user.emailVerified ? Colors.green.shade50 : Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: user.emailVerified ? Colors.green : Colors.amber.shade800,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                user.emailVerified ? Icons.verified : Icons.warning_amber_rounded,
                                size: 14,
                                color: user.emailVerified ? Colors.green : Colors.amber.shade800,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                user.emailVerified ? 'Email Terverifikasi' : 'Belum Diverifikasi',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: user.emailVerified
                                      ? Colors.green.shade900
                                      : Colors.amber.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 32),

                        // Detail Data Firebase
                        _barisInfo('Provider', provider),
                        const SizedBox(height: 10),
                        _barisInfo('User ID (UID)', uid),
                        const SizedBox(height: 10),
                        _barisInfo(
                          'Waktu Dibuat',
                          user.metadata.creationTime?.toLocal().toString() ?? '-',
                        ),
                        const SizedBox(height: 10),
                        _barisInfo(
                          'Login Terakhir',
                          user.metadata.lastSignInTime?.toLocal().toString() ?? '-',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Kirim Email Verifikasi (jika belum diverifikasi)
                if (!user.emailVerified)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade700,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.mark_email_read),
                    label: const Text('Kirim Link Verifikasi Email'),
                    onPressed: () async {
                      try {
                        await user.sendEmailVerification();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Link verifikasi berhasil dikirim ke inbox email Anda!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Gagal mengirim: $e'), backgroundColor: Colors.red),
                        );
                      }
                    },
                  ),

                const SizedBox(height: 12),

                // Tombol Logout Besar
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('Keluar dari Akun (Logout)'),
                  onPressed: () => LayananAuth.keluarAkun(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _barisInfo(String label, String nilai) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            nilai,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------
// 5. LAYAR PANDUAN SETUP (JIKA FIREBASE GAGAL INISIALISASI)
// -----------------------------------------------------------------------
class LayarPanduanSetupFirebase extends StatelessWidget {
  final String? pesanError;

  const LayarPanduanSetupFirebase({super.key, this.pesanError});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Firebase Diperlukan'),
        backgroundColor: Colors.amber.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber, size: 36),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Koneksi Firebase Belum Terhubung',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (pesanError != null) ...[
              Text(
                'Detail: $pesanError',
                style: TextStyle(fontSize: 12, color: Colors.red.shade700),
              ),
              const SizedBox(height: 12),
            ],
            _langkahCard(
              'Langkah 1: Buat Proyek Firebase',
              'Buka https://console.firebase.google.com lalu klik "Add Project".',
            ),
            _langkahCard(
              'Langkah 2: Aktifkan Google Sign-In',
              'Di Firebase Console, buka menu Build > Authentication > Sign-in method, lalu aktifkan provider "Google" (dan "Email/Password").',
            ),
            _langkahCard(
              'Langkah 3: Hubungkan Flutter ke Firebase',
              'Jalankan perintah ini di terminal:\n\nflutterfire configure\n\natau isi lib/firebase_options.dart dari Project Settings Firebase Console.',
            ),
            const SizedBox(height: 20),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.preview),
                    label: const Text('Pratinjau Tampilan UI Login'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LayarFormAuth()),
                      );
                    },
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.view_carousel),
                    label: const Text('Pratinjau Carousel Ibukota'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const HalamanCarouselIbukota()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _langkahCard(String judul, String isi) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(isi, style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.3)),
          ],
        ),
      ),
    );
  }
}
