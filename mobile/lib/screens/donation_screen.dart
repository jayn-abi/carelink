import 'package:facebook_replication/screens/in_kind_donation_screen.dart';
import 'package:facebook_replication/screens/monetary_donation_screen.dart';
import 'package:flutter/material.dart';
import '../models/need_model.dart';

class DonationScreen extends StatefulWidget {
  final Need need;
  const DonationScreen({super.key, required this.need});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  String donationType = 'Cash';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE5E5),
      appBar: AppBar(
        title: const Text('Make a Donation'),
        backgroundColor: const Color(0xFFFFE5E5),
        foregroundColor: const Color(0xFF756AB6),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Donation Type',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Cash Donation
            InkWell(
              onTap: () => setState(() => donationType = 'Cash'),
              child: _buildOption(
                icon: 'assets/images/cash.png',
                title: 'Cash Donation',
                subtitle: 'Donate cash',
                selected: donationType == 'Cash',
              ),
            ),

            // In-Kind Donation
            InkWell(
              onTap: () => setState(() => donationType = 'In-Kind'),
              child: _buildOption(
                icon: 'assets/images/in_kind.png',
                title: 'In-Kind Donation',
                subtitle: 'Donate goods or supplies',
                selected: donationType == 'In-Kind',
              ),
            ),

            // Donate button
            Container(
              margin: const EdgeInsets.only(top: 24),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE5E5), Color(0xFFE0AED0), Color(0xFFAC87C5)],
                  stops: [0.0, 0.5, 1.0],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                border: Border.all(color: Color(0xFF756AB6), width: 0.5),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  if (donationType == 'In-Kind') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InKindDonationScreen(
                          need: widget.need,
                          needId: widget.need.id,
                          orphanageName: widget.need.orphanageName,
                        ),
                      ),
                    );
                  } else if (donationType == 'Cash') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MonetaryDonationScreen(
                          need: widget.need, 
                        ),
                      ),
                    );
                  }
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Donate',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required String icon,
    required String title,
    required String subtitle,
    required bool selected,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF756AB6), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: const Color(0xFF756AB6),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Image.asset(icon, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF756AB6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF756AB6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
