import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vankak/landing_checkout.dart';
import 'package:vankak/produk.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class GopayPinPage extends StatefulWidget {
  const GopayPinPage({super.key});

  @override
  State<GopayPinPage> createState() => _GopayPinPageState();
}

class _GopayPinPageState extends State<GopayPinPage> {
  String pin = '';
  bool error = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PIN Gopay'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Masukkan PIN Gopay Anda',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            PinCodeTextField(
              appContext: context,
              length: 6, // jumlah digit PIN
              obscureText: true,
              animationType: AnimationType.fade,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(8),
                fieldHeight: 50,
                fieldWidth: 40,
                activeFillColor: Colors.white,
                selectedFillColor: Colors.blue.shade50,
                inactiveFillColor: Colors.grey.shade200,
              ),
              animationDuration: const Duration(milliseconds: 300),
              backgroundColor: Colors.transparent,
              enableActiveFill: true,
              onChanged: (value) {
                setState(() {
                  pin = value;
                  error = false;
                });
              },
              onCompleted: (value) {
                pin = value;
              },
            ),
            if (error)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'PIN salah, coba lagi!',
                  style: GoogleFonts.poppins(color: Colors.red),
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (pin.length == 6) {
                  Navigator.pop(context, true); // lanjut ke checkout
                } else {
                  setState(() => error = true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(
                'Konfirmasi',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Kembali',
                style: GoogleFonts.poppins(color: Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName ?? user?.email ?? 'User';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 24),
              Text(
                'Pembayaran Berhasil',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Nama: $userName',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Metode Pembayaran: $paymentMethod',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Total: Rp$total',
                style: GoogleFonts.poppins(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Produk()),
                  );
                },
                child: const Text('Belanja lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
