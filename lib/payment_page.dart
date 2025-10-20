import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vankak/checkout_page.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  bool _isDigitalExpanded = false;
  String? selectedMethod;

  void selectPayment(String method, {bool pop = true}) {
    setState(() {
      selectedMethod = method;
    });
    if (pop) {
      Future.delayed(const Duration(milliseconds: 300), () {
        Navigator.pop(context, method);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Metode Pembayaran",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPaymentTile(
              icon: Icons.delivery_dining,
              title: "COD",
              onTap: () => selectPayment("COD"),
              isSelected: selectedMethod == "COD",
            ),
            const Divider(),
            _buildExpandableTile(),
            const Divider(),
            _buildPaymentTile(
              icon: Icons.account_balance,
              title: "Transfer Bank",
              onTap: () => selectPayment("Transfer Bank"),
              isSelected: selectedMethod == "Transfer Bank",
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(icon, size: 36, color: Colors.black87),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.black87),
      onTap: onTap,
    );
  }

  Widget _buildExpandableTile() {
    return Column(
      children: [
        ListTile(
          leading: const Icon(
            Icons.credit_card,
            size: 36,
            color: Colors.black87,
          ),
          title: Text(
            "Dompet Digital",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          trailing: Icon(
            _isDigitalExpanded ? Icons.expand_less : Icons.chevron_right,
            color: Colors.black87,
          ),
          onTap: () => setState(() => _isDigitalExpanded = !_isDigitalExpanded),
        ),
        if (_isDigitalExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Column(
              children: [
                _buildDigitalOption(
                  "Dana",
                  "https://seeklogo.com/images/D/dana-logo-26A2E8B825-seeklogo.com.png",
                ),
                _buildDigitalOption(
                  "Gopay",
                  "https://seeklogo.com/images/G/gopay-logo-0507B1DDE9-seeklogo.com.png",
                ),
                _buildDigitalOption(
                  "ShopeePay",
                  "https://seeklogo.com/images/S/shopeepay-logo-236C2F9918-seeklogo.com.png",
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDigitalOption(String name, String logoUrl) {
    return ListTile(
      leading: Image.network(logoUrl, width: 30, height: 30),
      title: Text(name, style: GoogleFonts.poppins(fontSize: 14)),
      onTap: () => selectPayment(name, pop: true),
    );
  }
}
