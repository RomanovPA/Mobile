import 'package:flutter/material.dart';
import 'carousel_ibukota.dart';

// =======================================================================
// MAIN ENTRY POINT (RINGKAS & BERSIH)
// Logika carousel dipisah di file: lib/carousel_ibukota.dart
// Data URL web disimpan di file: assets/data/ibukota.yaml
// =======================================================================

void main() => runApp(const CarouselIbukotaApp());

class CarouselIbukotaApp extends StatelessWidget {
  const CarouselIbukotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carousel Ibukota Dunia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF3F6F8),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          leading: const Icon(Icons.public),
          title: const Text(
            'Ibukota Dunia',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          actions: const <Widget>[
            Padding(
              padding: EdgeInsetsDirectional.only(end: 16.0),
              child: CircleAvatar(
                backgroundColor: Colors.white24,
                foregroundColor: Colors.white,
                child: Icon(Icons.travel_explore),
              ),
            ),
          ],
        ),
        body: const CarouselIbukota(),
      ),
    );
  }
}
