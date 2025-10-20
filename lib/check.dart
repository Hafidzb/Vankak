import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vankak/detail.dart';

class Check extends StatelessWidget {
  final Map<String, dynamic> product;

  const Check({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        (product['images'] != null && (product['images'] as List).isNotEmpty)
        ? (product['images'] as List).first.toString()
        : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("Check", style: GoogleFonts.poppins()),
      ),
    );
  }
}
