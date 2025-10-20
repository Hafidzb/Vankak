import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'produk.dart';

class LandingCheckoutPage extends StatelessWidget {
  final String paymentMethod;
  final double total;
  const LandingCheckoutPage({
    super.key,
    required this.paymentMethod,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Check logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.shade100,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 80,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pembayaran Berhasil!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Tampilkan icon sesuai metode pembayaran
            if (paymentMethod.toLowerCase().contains('gopay'))
              Image.asset('assets/images/kartu.png', width: 60)
            else if (paymentMethod.toLowerCase().contains('dana'))
              Image.asset('assets/images/hp.png', width: 60)
            else if (paymentMethod.toLowerCase().contains('ovo'))
              Image.asset('assets/images/olah.png', width: 60)
            else if (paymentMethod.toLowerCase().contains('bank'))
              Image.asset('assets/images/rumah.png', width: 60)
            else
              Image.asset('assets/images/splash.png', width: 60),
            const SizedBox(height: 12),
            Text(
              'Metode: $paymentMethod',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            Text(
              'Total: \$${total.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Produk()),
                  (route) => false,
                );
              },
              child: const Text('Belanja lagi'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                // TODO: Implement daftar transaksi page
              },
              child: const Text('Lihat daftar transaksi'),
            ),
          ],
        ),
      ),
    );
  }
}
