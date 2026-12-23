// =======================================================================
// TUGAS QUIZ PEMROGRAMAN MOBILE
// INSTRUKSI:
// 1. Buat project sederhana dengan minimal 3 screen.
// 2. Tentukan komponen visualnya (primary font, primary button, custom card, dst).
// 3. Buat kode custom untuk masing-masing komponen yang telah ditentukan.
// =======================================================================

/*
DESAIN SISTEM DESAIN & KOMPONEN VISUAL:
1. Primary Font:
   Menggunakan font bergaya Modern Sans (Default TextStyle dengan letterSpacing,
   ketebalan w600/w700, dan palet warna Brand Coffee/Amber).
2. Primary Button (CustomPrimaryButton):
   Tombol aksi utama berwarna cokelat kopi (Color(0xFF6F4E37)), sudut melengkung 12px,
   padding seragam, efek elevasi lembut, dan teks tebal putih.
3. Secondary Button (CustomSecondaryButton):
   Tombol aksi kedua berupa outlined button dengan border warna aksen kopi dan latar transparan.
4. Custom Card (CustomMenuCard):
   Container kartu menu dengan borderRadius 16px, latar putih, dan bayangan lembut (boxShadow).
5. Custom Badge (CustomTagBadge):
   Badge penanda kategori kopi (misal 'Best Seller', 'Hot', 'Iced').

STRUKTUR 3 SCREEN:
- Screen 1: Welcome / Onboarding Screen (Halaman pembuka & perkenalan aplikasi)
- Screen 2: Catalog / Coffee Menu Screen (Daftar menu minuman dengan CustomMenuCard)
- Screen 3: Order Detail Screen (Detail item kopi, pilihan ukuran, dan konfirmasi pesan)
*/

import 'package:flutter/material.dart';

// =======================================================================
// A. KODE CUSTOM UNTUK KOMPONEN VISUAL
// =======================================================================

// 1. Custom Component: Primary Font / Heading
class CustomHeadingText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color? color;
  final TextAlign? textAlign;

  const CustomHeadingText({
    super.key,
    required this.text,
    this.fontSize = 22.0,
    this.color,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color ?? const Color(0xFF3E2723), // Warna cokelat tua kopi
      ),
    );
  }
}

// 2. Custom Component: Primary Button
class CustomPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  const CustomPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6F4E37), // Brand Coffee Brown
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(text),
          ],
        ),
      ),
    );
  }
}

// 3. Custom Component: Secondary Button (Outlined)
class CustomSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF6F4E37), width: 1.5),
          foregroundColor: const Color(0xFF6F4E37),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// 4. Custom Component: Tag Badge
class CustomTagBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const CustomTagBadge({
    super.key,
    required this.label,
    this.backgroundColor = const Color(0xFFEFEBE9),
    this.textColor = const Color(0xFF5D4037),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// 5. Custom Component: Menu Card
class CustomMenuCard extends StatelessWidget {
  final String title;
  final String category;
  final double price;
  final IconData icon;
  final VoidCallback onTap;

  const CustomMenuCard({
    super.key,
    required this.title,
    required this.category,
    required this.price,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: const Color(0xFFD7CCC8).withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF4E342E), size: 30),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              CustomTagBadge(label: category),
              const SizedBox(height: 6),
              Text(
                'Rp ${price.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Color(0xFF6F4E37),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          onTap: onTap,
        ),
      ),
    );
  }
}

// =======================================================================
// B. IMPLEMENTASI 3 SCREEN
// =======================================================================

// Model Kopi
class CoffeeItem {
  final String name;
  final String category;
  final double price;
  final String description;
  final IconData icon;

  CoffeeItem({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
  });
}

// Data Menu Kopi
final List<CoffeeItem> daftarMenuKopi = [
  CoffeeItem(
    name: "Espresso Romano Single",
    category: "Signature Coffee",
    price: 22000,
    description: "Ekstraksi kopi murni dengan aroma pekat dan sentuhan rasa citrus lemon segar.",
    icon: Icons.coffee,
  ),
  CoffeeItem(
    name: "Caramel Macchiato Iced",
    category: "Best Seller",
    price: 32000,
    description: "Perpaduan susu segar lembut, sirup karamel bakar, dan shot espresso premium.",
    icon: Icons.local_cafe,
  ),
  CoffeeItem(
    name: "Caffe Latte Creamy",
    category: "Favorite",
    price: 28000,
    description: "Espresso seimbang dengan steamed milk yang bertekstur microfoam lembut.",
    icon: Icons.coffee_maker,
  ),
  CoffeeItem(
    name: "Matcha Coffee Fusion",
    category: "Specialty",
    price: 35000,
    description: "Paduan unik bubuk matcha murni dari Kyoto dengan kopi espresso aromatik.",
    icon: Icons.emoji_food_beverage,
  ),
];

// -----------------------------------------------------------------------
// SCREEN 1: WELCOME SCREEN (Halaman Pembuka)
// -----------------------------------------------------------------------
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon Logo Aplikasi Kopi
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF6F4E37),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6F4E37).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.coffee, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 32),

              // Komponen Visual: Custom Heading
              const CustomHeadingText(
                text: "KopiKita Café",
                fontSize: 30,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                "Nikmati seduhan kopi nusantara terbaik langsung dari barista profesional.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.brown.shade400,
                  height: 1.4,
                ),
              ),
              const Spacer(),

              // Komponen Visual: Custom Primary Button untuk Masuk ke Screen 2
              CustomPrimaryButton(
                text: "Jelajahi Menu Kopi",
                icon: Icons.restaurant_menu,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MenuListScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text(
                "Proyek Quiz Pemrograman Mobile",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------
// SCREEN 2: MENU LIST SCREEN (Halaman Katalog Menu Kopi)
// -----------------------------------------------------------------------
class MenuListScreen extends StatelessWidget {
  const MenuListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F5),
      appBar: AppBar(
        title: const Text("Pilihan Menu KopiKita"),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CustomHeadingText(
            text: "Daftar Minuman Spesial",
            fontSize: 20,
          ),
          const SizedBox(height: 4),
          Text(
            "Pilih varian favorit Anda untuk melihat detail racikan",
            style: TextStyle(color: Colors.brown.shade400, fontSize: 13),
          ),
          const SizedBox(height: 18),

          // Komponen Visual: CustomMenuCard untuk setiap item kopi
          ...daftarMenuKopi.map((coffee) => CustomMenuCard(
                title: coffee.name,
                category: coffee.category,
                price: coffee.price,
                icon: coffee.icon,
                onTap: () {
                  // Berpindah ke Screen 3
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderDetailScreen(coffee: coffee),
                    ),
                  );
                },
              )),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// SCREEN 3: ORDER DETAIL SCREEN (Halaman Detail Pesanan Kopi)
// -----------------------------------------------------------------------
class OrderDetailScreen extends StatefulWidget {
  final CoffeeItem coffee;
  const OrderDetailScreen({super.key, required this.coffee});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  // Variabel literal sederhana pencatat pesanan
  int jumlahPesananKopi = 1;
  String ukuranCupDipilih = "Regular";

  @override
  Widget build(BuildContext context) {
    final double totalHargaPesanan = widget.coffee.price * jumlahPesananKopi;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8F5),
      appBar: AppBar(
        title: Text(widget.coffee.name),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Ikon Minuman
            Center(
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7CCC8).withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.coffee.icon, size: 65, color: const Color(0xFF4E342E)),
              ),
            ),
            const SizedBox(height: 24),

            // Judul & Kategori
            CustomTagBadge(label: widget.coffee.category),
            const SizedBox(height: 8),
            CustomHeadingText(text: widget.coffee.name, fontSize: 22),
            const SizedBox(height: 8),
            Text(
              "Rp ${widget.coffee.price.toStringAsFixed(0)} / cup",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6F4E37),
              ),
            ),
            const Divider(height: 30),

            // Deskripsi
            const Text(
              "Karakteristik & Racikan:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              widget.coffee.description,
              style: TextStyle(color: Colors.brown.shade700, height: 1.4),
            ),
            const SizedBox(height: 20),

            // Pilihan Ukuran Cup
            const Text("Pilihan Ukuran:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: ["Regular", "Large"].map((size) {
                final isSelected = ukuranCupDipilih == size;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    label: Text(size),
                    selected: isSelected,
                    selectedColor: const Color(0xFF6F4E37),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (val) {
                      setState(() => ukuranCupDipilih = size);
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Pengatur Kuantitas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Jumlah Pesanan:", style: TextStyle(fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Color(0xFF6F4E37)),
                      onPressed: () {
                        if (jumlahPesananKopi > 1) setState(() => jumlahPesananKopi--);
                      },
                    ),
                    Text(
                      '$jumlahPesananKopi',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: Color(0xFF6F4E37)),
                      onPressed: () {
                        setState(() => jumlahPesananKopi++);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Komponen Visual: Custom Primary Button untuk pesan
            CustomPrimaryButton(
              text: "Pesan Sekarang (Rp ${totalHargaPesanan.toStringAsFixed(0)})",
              icon: Icons.check,
              onPressed: () {
                // Tampilkan dialog konfirmasi
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Pesanan Diterima!"),
                    content: Text(
                      "Pesanan $jumlahPesananKopi cup ${widget.coffee.name} ($ukuranCupDipilih) sedang diproses oleh barista.",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context); // Kembali ke daftar menu
                        },
                        child: const Text("Kembali ke Menu"),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Komponen Visual: Custom Secondary Button untuk batal
            CustomSecondaryButton(
              text: "Batal / Kembali",
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// Entry Point Quiz
void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Quiz Pemrograman Mobile - KopiKita',
    home: WelcomeScreen(),
  ));
}
