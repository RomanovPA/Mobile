import 'package:flutter/material.dart';
import 'package:get/get.dart';

// MODEL PRODUK & CONTROLLER KERANJANG

class ProductP11 {
  final int id;
  final String name;
  final double price;
  final String category;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String? promoBadge;

  const ProductP11({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.promoBadge,
  });
}

final List<ProductP11> katalogP11 = [
  const ProductP11(
    id: 1,
    name: 'Sneakers Running Pro',
    price: 489000,
    category: 'Fashion',
    description: 'Sepatu lari ringan dengan sol empuk dan sirkulasi udara optimal.',
    icon: Icons.directions_run,
    accentColor: Color(0xFF6A1B9A),
    promoBadge: 'Diskon 20%',
  ),
  const ProductP11(
    id: 2,
    name: 'Headphone Studio ANC',
    price: 799000,
    category: 'Elektronik',
    description: 'Audio jernih dengan Active Noise Cancelling dan baterai 30 jam.',
    icon: Icons.headphones,
    accentColor: Color(0xFF4A148C),
    promoBadge: 'Stok Terbatas',
  ),
  const ProductP11(
    id: 3,
    name: 'Jaket Windbreaker Urban',
    price: 295000,
    category: 'Fashion',
    description: 'Tahan angin dan percikan air, nyaman dipakai berkendara harian.',
    icon: Icons.checkroom,
    accentColor: Color(0xFF7B1FA2),
  ),
  const ProductP11(
    id: 4,
    name: 'Smartwatch Chrono Fit',
    price: 625000,
    category: 'Elektronik',
    description: 'Pantau detak jantung, langkah, dan notifikasi langsung di pergelangan.',
    icon: Icons.watch,
    accentColor: Color(0xFF512DA8),
    promoBadge: 'Terlaris',
  ),
];

class CartControllerP11 extends GetxController {
  final jumlahItem = 0.obs;
  final daftarItem = <String>[].obs;

  void addToCart(ProductP11 product) {
    jumlahItem.value++;
    daftarItem.add(product.name);
  }
}

// THEME DATA KONSISTEN TOKOKITA

ThemeData buildTokoKitaTheme() {
  const warnaUtama = Color(0xFF6A1B9A);
  const warnaAksen = Color(0xFFFF6F00);

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: warnaUtama,
      primary: warnaUtama,
      secondary: warnaAksen,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: warnaUtama,
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B4E)),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D1B4E)),
      bodyMedium: TextStyle(fontSize: 13, color: Colors.black87),
    ),
  );
}

// HALAMAN UTAMA PERTEMUAN 11 (THEMED CATALOG + ANIMASI)

class Pertemuan11AnimasiPage extends StatefulWidget {
  const Pertemuan11AnimasiPage({super.key});

  @override
  State<Pertemuan11AnimasiPage> createState() => _Pertemuan11AnimasiPageState();
}

class _Pertemuan11AnimasiPageState extends State<Pertemuan11AnimasiPage> {
  late final CartControllerP11 _cartCtrl;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _cartCtrl = Get.isRegistered<CartControllerP11>()
        ? Get.find<CartControllerP11>()
        : Get.put(CartControllerP11());
  }

  @override
  Widget build(BuildContext context) {
    final tema = buildTokoKitaTheme();

    return Theme(
      data: tema,
      child: Builder(
        builder: (themedCtx) {
          final pages = [
            _TabKatalogAnimasi(cartCtrl: _cartCtrl),
            const _TabRiwayatStatusAnimasi(),
            const _TabLoginThemed(),
          ];

          return Scaffold(
            appBar: AppBar(
              title: const Text('Pertemuan 11: UI & Animasi'),
              actions: [
                Obx(() => Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Center(
                        child: Badge(
                          label: Text('${_cartCtrl.jumlahItem.value}'),
                          child: const Icon(Icons.shopping_cart),
                        ),
                      ),
                    )),
              ],
            ),
            body: pages[_tabIndex],
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _tabIndex,
              selectedItemColor: Theme.of(themedCtx).colorScheme.primary,
              onTap: (i) => setState(() => _tabIndex = i),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.auto_awesome), label: 'Katalog Animasi'),
                BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'Status Pesanan'),
                BottomNavigationBarItem(icon: Icon(Icons.login), label: 'Tema Login'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TabKatalogAnimasi extends StatelessWidget {
  final CartControllerP11 cartCtrl;

  const _TabKatalogAnimasi({required this.cartCtrl});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: katalogP11.length,
      itemBuilder: (context, index) {
        return ProductCardAnimasi(
          product: katalogP11[index],
          cartCtrl: cartCtrl,
        );
      },
    );
  }
}

// PRODUCT CARD (ANIMATED SCALE + ANIMATED OPACITY + HERO)

class ProductCardAnimasi extends StatefulWidget {
  final ProductP11 product;
  final CartControllerP11 cartCtrl;

  const ProductCardAnimasi({
    super.key,
    required this.product,
    required this.cartCtrl,
  });

  @override
  State<ProductCardAnimasi> createState() => _ProductCardAnimasiState();
}

class _ProductCardAnimasiState extends State<ProductCardAnimasi> {
  bool _isFavorite = false;
  double _favoriteScale = 1.0;
  double _badgeOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _badgeOpacity = 1.0);
      }
    });
  }

  Future<void> _toggleFavorit() async {
    setState(() {
      _isFavorite = !_isFavorite;
      _favoriteScale = 1.38;
    });
    await Future.delayed(const Duration(milliseconds: 160));
    if (mounted) {
      setState(() => _favoriteScale = 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final p = widget.product;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Theme(
                data: tema,
                child: ProductDetailAnimasiPage(product: p, cartCtrl: widget.cartCtrl),
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'product-image-${p.id}',
                child: Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: p.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(p.icon, size: 38, color: p.accentColor),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.promoBadge != null)
                      AnimatedOpacity(
                        opacity: _badgeOpacity,
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.easeOut,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: tema.colorScheme.secondary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            p.promoBadge!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: tema.colorScheme.secondary,
                            ),
                          ),
                        ),
                      ),
                    Text(p.name, style: tema.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Rp ${p.price.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: tema.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        AddToCartButton(
                          onPressed: () {
                            widget.cartCtrl.addToCart(p);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${p.name} ditambahkan ke keranjang!'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                        const Spacer(),
                        AnimatedScale(
                          scale: _favoriteScale,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.elasticOut,
                          child: IconButton(
                            icon: Icon(
                              _isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: _isFavorite ? Colors.red : Colors.grey,
                            ),
                            onPressed: _toggleFavorit,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ANIMASI EKSPLISIT: ADD TO CART BUTTON (AnimationController + Tween)

class AddToCartButton extends StatefulWidget {
  final VoidCallback onPressed;

  const AddToCartButton({super.key, required this.onPressed});

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  bool _baruDitambahkan = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    widget.onPressed();
    setState(() => _baruDitambahkan = true);
    await _controller.forward(from: 0.0);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() => _baruDitambahkan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        );
      },
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: _baruDitambahkan
              ? Colors.green.shade700
              : Theme.of(context).colorScheme.primary,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        icon: Icon(
          _baruDitambahkan ? Icons.check : Icons.add_shopping_cart,
          size: 16,
        ),
        label: Text(
          _baruDitambahkan ? 'Masuk!' : '+ Keranjang',
          style: const TextStyle(fontSize: 12),
        ),
        onPressed: _handleTap,
      ),
    );
  }
}

// HALAMAN DETAIL PRODUK (TUJUAN HERO ANIMATION)

class ProductDetailAnimasiPage extends StatelessWidget {
  final ProductP11 product;
  final CartControllerP11 cartCtrl;

  const ProductDetailAnimasiPage({
    super.key,
    required this.product,
    required this.cartCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'product-image-${product.id}',
              child: Container(
                height: 210,
                decoration: BoxDecoration(
                  color: product.accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(product.icon, size: 110, color: product.accentColor),
              ),
            ),
            const SizedBox(height: 20),
            Text(product.name, style: tema.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Rp ${product.price.toStringAsFixed(0)} • ${product.category}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: tema.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(product.description, style: const TextStyle(fontSize: 14, height: 1.5)),
            const Spacer(),
            AddToCartButton(
              onPressed: () {
                cartCtrl.addToCart(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} masuk keranjang!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ANIMASI IMPLISIT BADGE STATUS PESANAN

class _TabRiwayatStatusAnimasi extends StatefulWidget {
  const _TabRiwayatStatusAnimasi();

  @override
  State<_TabRiwayatStatusAnimasi> createState() => _TabRiwayatStatusAnimasiState();
}

class _TabRiwayatStatusAnimasiState extends State<_TabRiwayatStatusAnimasi> {
  final List<Map<String, String>> _orders = [
    {'id': 'ORD-101', 'item': 'Sneakers Running Pro', 'status': 'Diproses'},
    {'id': 'ORD-102', 'item': 'Headphone Studio ANC', 'status': 'Diproses'},
    {'id': 'ORD-103', 'item': 'Smartwatch Chrono Fit', 'status': 'Selesai'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final item = _orders[index];
        final selesai = item['status'] == 'Selesai';
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text('${item['id']} • ${item['item']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Ketuk badge atau tombol untuk animasi status'),
            trailing: GestureDetector(
              onTap: () {
                setState(() {
                  item['status'] = selesai ? 'Diproses' : 'Selesai';
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: selesai ? Colors.green.shade100 : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selesai ? Colors.green.shade700 : Colors.orange.shade800,
                  ),
                ),
                child: Text(
                  item['status']!,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: selesai ? Colors.green.shade900 : Colors.orange.shade900,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// HALAMAN LOGIN DENGAN TEMA KONSISTEN

class _TabLoginThemed extends StatelessWidget {
  const _TabLoginThemed();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.storefront, size: 48, color: tema.colorScheme.primary),
                  const SizedBox(height: 10),
                  Text('Login TokoKita', textAlign: TextAlign.center, style: tema.textTheme.titleLarge),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const TextField(
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tampilan Login sudah memakai Theme.of(context)!')),
                      );
                    },
                    child: const Text('Masuk dengan Tema TokoKita'),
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
