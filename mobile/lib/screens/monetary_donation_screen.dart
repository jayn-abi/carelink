import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/need_model.dart';
import '../services/monetary_donation_service.dart';

class MonetaryDonationScreen extends StatefulWidget {
  final Need need; // pass the Need so we have orphanage + id

  const MonetaryDonationScreen({super.key, required this.need});

  @override
  State<MonetaryDonationScreen> createState() => _MonetaryDonationScreenState();
}

class _MonetaryDonationScreenState extends State<MonetaryDonationScreen> {
  final _detailsFormKey = GlobalKey<FormState>(); // Step 1
  final _contactFormKey = GlobalKey<FormState>(); // Step 2
  final MonetaryService _donationService = MonetaryService();

  int _currentStep = 0;

  // Controllers
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _donorNameController = TextEditingController();
  final TextEditingController _donorEmailController = TextEditingController();
  final TextEditingController _donorPhoneController = TextEditingController();

  String? _selectedNeed;
  bool _isRecurring = false;
  File? _receiptFile;
  bool _loading = false;

  Future<void> _pickReceipt() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _receiptFile = File(picked.path));
    }
  }

  void _setPresetAmount(int value) {
    _amountController.text = value.toString();
  }

  Future<void> _submitDonation() async {
    if (_contactFormKey.currentState!.validate() && _receiptFile != null) {
      setState(() => _loading = true);

      try {
        final response = await _donationService.uploadReceiptDonation(
          needId: widget.need.id,
          donorName: _donorNameController.text.trim(),
          amount: int.tryParse(_amountController.text.trim()) ?? 0,
          paymentType: "gcash", // always gcash for now
          receiptPath: _receiptFile!.path,
          donorEmail: _donorEmailController.text.trim(),
          donorPhone: _donorPhoneController.text.trim(),
          isRecurring: _isRecurring,
        );

        print("✅ Donation response: $response");
        setState(() => _currentStep = 2); // success screen
      } catch (e) {
        print("❌ Error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      } finally {
        setState(() => _loading = false);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete details and upload receipt")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFFFE5E5);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _currentStep == 2
          ? null
          : AppBar(
              backgroundColor: backgroundColor,
              elevation: 0,
              foregroundColor: const Color(0xFF756AB6),
              title: const Text('Make a Donation'),
            ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _currentStep == 0
            ? _buildDonationDetails()
            : _currentStep == 1
                ? _buildConfirmation()
                : _buildSuccess(),
      ),
    );
  }


  Widget _buildDonationDetails() {
    return Form(
      key: _detailsFormKey,
      child: ListView(
        children: [
          const SizedBox(height: 20),

          _label("Orphanage"),
          _styledTextField(initialValue: widget.need.orphanageName, enabled: false),
          const SizedBox(height: 14),

          _label("Select Need"),
          _styledDropdown(
            value: _selectedNeed,
            items: ["General Fund", "School Supplies", "Medical Assistance"],
            onChanged: (val) => setState(() => _selectedNeed = val),
          ),
          const SizedBox(height: 14),

          _label("Amount (₱)"),
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration(hint: "0.00"),
            validator: (v) => v!.isEmpty ? 'Required' : null,
            style: const TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _presetButton(100),
              _presetButton(250),
              _presetButton(500),
              _presetButton(1000),
            ],
          ),
          const SizedBox(height: 20),

          _label("Account Details"),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Account Name: ${widget.need.orphanageName}",
                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text("\nGcash Number: \n0917-123-4567\n", style: TextStyle(color: Colors.black)),
                const Text("Account Number: \nBDO - 1234567890", style: TextStyle(color: Colors.black)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _label("Upload Receipt"),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickReceipt,
                icon: const Icon(Icons.upload_file),
                label: const Text("Upload"),
              ),
              const SizedBox(width: 12),
              if (_receiptFile != null)
                Expanded(
                  child: Text(
                    "File: ${_receiptFile!.path.split('/').last}",
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),

          _gradientButton("Continue", () {
            if (_detailsFormKey.currentState!.validate() && _receiptFile != null) {
              setState(() => _currentStep = 1);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please fill all fields and upload receipt")),
              );
            }
          }),
        ],
      ),
    );
  }

 
Widget _buildConfirmation() {
  return Form(
    key: _contactFormKey,
    child: ListView(
      children: [
        const Text(
          "Confirmation",
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF756AB6),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              _summaryRow("Orphanage:", widget.need.orphanageName),
              _summaryRow("Need:", _selectedNeed ?? "General Fund"),
              _summaryRow("Amount:", "₱${_amountController.text}"),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _label("Donor Information"),
        TextFormField(
          controller: _donorNameController,
          decoration: _inputDecoration(hint: "Full Name"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _donorEmailController,
          decoration: _inputDecoration(hint: "Email"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _donorPhoneController,
          decoration: _inputDecoration(hint: "Phone"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 20),

        
        CheckboxListTile(
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text(
            "Make this a monthly recurring donation",
            style: TextStyle(color: Color(0xFF756AB6)),
          ),
          value: _isRecurring,
          onChanged: (val) => setState(() => _isRecurring = val ?? false),
        ),

        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: _gradientButton("Back", () {
                setState(() => _currentStep = 0);
              }),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _gradientButton("Submit", _submitDonation),
            ),
          ],
        ),
      ],
    ),
  );
}


  // --- STEP 3: Success Screen ---

Widget _buildSuccess() {
  return Scaffold(
    backgroundColor: const Color(0xFFFFE5E5),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Color(0xFF756AB6), width: 2),
              ),
              child: const Icon(
                Icons.check,
                size: 48,
                color: Color(0xFF756AB6),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "Thank You for Your Donation!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF756AB6),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            const Text(
              "Your donation has been successfully\nprocessed and will make huge impact.",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFFAC87C5),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            
            SizedBox(
              width: double.infinity, 
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFE5E5),
                      Color(0xFFE0AED0),
                      Color(0xFFAC87C5),
                    ],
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
                    padding: const EdgeInsets.symmetric(
                      vertical: 16, // more height
                      horizontal: 24, // more padding
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text(
                    "Make Another Donation",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


  // --- HELPERS ---
  Widget _presetButton(int value) {
    return ElevatedButton(
      onPressed: () => _setPresetAmount(value),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF756AB6),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF756AB6), width: 1),
        ),
      ),
      child: Text("₱$value"),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFAC87C5), fontSize: 14)),
        Text(value, style: const TextStyle(color: Colors.black, fontSize: 14)),
      ],
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(fontSize: 14, color: Color(0xFF756AB6)));
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 1.2),
      ),
    );
  }

  Widget _styledTextField({String? initialValue, bool enabled = true}) {
    return TextFormField(
      initialValue: initialValue,
      enabled: enabled,
      style: const TextStyle(color: Colors.black),
      decoration: _inputDecoration(),
    );
  }

  Widget _styledDropdown({
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: _inputDecoration(),
      items: items.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
      onChanged: onChanged,
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF756AB6), width: 0.8),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 6,
          offset: const Offset(0, 3),
        )
      ],
    );
  }

  Widget _gradientButton(String text, VoidCallback onPressed) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE5E5), Color(0xFFE0AED0), Color(0xFFAC87C5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: Color(0xFF756AB6), width: 0.8),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
    );
  }
}
