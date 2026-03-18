import 'package:flutter/material.dart';
import '../models/need_model.dart';
import '../models/in_kind_donation_model.dart';
import '../services/in_kind_donation_service.dart';

class InKindDonationScreen extends StatefulWidget {
  final String needId;
  final String orphanageName;
  final Need need; // full Need object

  const InKindDonationScreen({
    Key? key,
    required this.needId,
    required this.orphanageName,
    required this.need,
  }) : super(key: key);

  @override
  State<InKindDonationScreen> createState() => _InKindDonationScreenState();
}

class _InKindDonationScreenState extends State<InKindDonationScreen> {
  final _itemFormKey = GlobalKey<FormState>(); // Step 1
  final _contactFormKey = GlobalKey<FormState>(); // Step 2
  final InKindDonationService _donationService = InKindDonationService();

  int _currentStep = 0;

  // Controllers
  final TextEditingController _itemDescriptionController =
      TextEditingController();
  final TextEditingController _estimatedValueController =
      TextEditingController();
  final TextEditingController _donorNameController = TextEditingController();
  final TextEditingController _donorEmailController = TextEditingController();
  final TextEditingController _donorPhoneController = TextEditingController();

  // Dropdowns
  String _itemCategory = 'Clothes';
  String _deliveryMethod = 'Drop-off';

  bool _confirmCondition = false;

  Future<void> _submitDonation() async {
    if (_contactFormKey.currentState!.validate() && _confirmCondition) {
      final donation = InKindDonation(
        needId: widget.needId,
        orphanageName: widget.orphanageName,
        itemCategory: _itemCategory,
        itemDescription: _itemDescriptionController.text.trim(),
        estimatedValue: double.tryParse(_estimatedValueController.text) ?? 0,
        deliveryMethod: _deliveryMethod,
        donorName: _donorNameController.text.trim(),
        donorEmail: _donorEmailController.text.trim(),
        donorPhone: _donorPhoneController.text.trim(),
        confirmCondition: _confirmCondition,
      );

      print("📤 Sending donation: ${donation.toJson()}");

      final success = await _donationService.createInKindDonation(donation);

      if (success) {
        print("✅ Donation created successfully");
        setState(() => _currentStep = 2); // success screen
      } else {
        print("❌ Backend rejected donation");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit donation')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields and confirm condition')),
      );
    }
  }

  @override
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
            title: const Text(
              'Make a Donation',
              style: TextStyle(color: Color(0xFF756AB6)),
            ),
          ),
    body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: _currentStep == 0
          ? _buildItemDetails()
          : _currentStep == 1
              ? _buildConfirmation()
              : _buildSuccess(),
    ),
  );
}


  
  Widget _buildItemDetails() {
    return Form(
      key: _itemFormKey,
      child: ListView(
        children: [
         const Text(
          "Item Details",
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF756AB6),
            fontWeight: FontWeight.bold, 
          ),
        ),

          const SizedBox(height: 24),

          _label("Orphanage"),
          _styledTextField(
            initialValue: widget.orphanageName,
            enabled: false,
            
          ),
          const SizedBox(height: 14),

          _label("Item Category"),
          _styledDropdown(
            value: _itemCategory,
            items: ['Clothes', 'Food', 'School Supplies', 'Toys', 'Others'],
            onChanged: (val) => setState(() => _itemCategory = val!),
          ),
          const SizedBox(height: 14),

          _label("Item Description"),
          TextFormField(
            controller: _itemDescriptionController,
            decoration: _inputDecoration(hint: "Describe the items you wish to donate"),
            validator: (v) => v!.isEmpty ? 'Required' : null,
            maxLines: 2,
           style: TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 14),

          _label("Estimated Value (₱)"),
          TextFormField(
            controller: _estimatedValueController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration(hint: "0.00"),
            style: const TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 14),

          _label("Delivery Method"),
          _styledDropdown(
            value: _deliveryMethod,
            items: ['Drop-off', 'Ship'],
            onChanged: (val) => setState(() => _deliveryMethod = val!),
          ),
          const SizedBox(height: 24),

          _gradientButton("Continue", () {
            if (_itemFormKey.currentState!.validate()) {
              setState(() => _currentStep = 1);
            }
          }),
        ],
      ),
    );
  }

  /// STEP 2 - Confirmation + Contact
Widget _buildConfirmation() {
  return Form(
    key: _contactFormKey,
    child: ListView(
      children: [
        const Text(
          "Payment & Confirmation",
          style: TextStyle(
            fontSize: 18,
            color: Color(0xFF756AB6),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Column(
            children: [
              _summaryRow("Orphanage:", widget.orphanageName),
              const SizedBox(height: 6),
              _summaryRow("Items:", _itemCategory),
              const SizedBox(height: 6),
              _summaryRow("Delivery:", _deliveryMethod),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ✅ Drop-off Info
        const Text(
          "Drop-off/Shipping Information",
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF756AB6),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("Sunshine Children's Home",
                  style: TextStyle(color: Colors.black, fontSize: 14)),
              SizedBox(height: 4),
              Text("123 Main Street, City, NCR 12345",
                  style: TextStyle(color: Colors.black, fontSize: 14)),
              SizedBox(height: 12),
              Text("Accepting donations:",
                  style: TextStyle(color: Color(0xFFAC87C5), fontSize: 14)),
              SizedBox(height: 2),
              Text("Mon-Fri: 9am - 5pm",
                  style: TextStyle(color: Colors.black, fontSize: 14)),
              Text("Sat: 10am - 2pm",
                  style: TextStyle(color: Colors.black, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 20),

        
        const Text(
          "Contact Information",
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF756AB6),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),

        TextFormField(
          controller: _donorNameController,
          decoration: _inputDecoration(hint: "Full Name"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
          style: const TextStyle(color: Colors.black),
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _donorEmailController,
          decoration: _inputDecoration(hint: "Email"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
          style: const TextStyle(color: Colors.black),
        ),
        const SizedBox(height: 12),

        TextFormField(
          controller: _donorPhoneController,
          decoration: _inputDecoration(hint: "Phone"),
          validator: (v) => v!.isEmpty ? 'Required' : null,
          style: const TextStyle(color: Colors.black),
        ),
        const SizedBox(height: 12),

        
        CheckboxListTile(
          dense: true, 
          contentPadding: EdgeInsets.zero, 
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text(
            'I confirm the items are in good condition',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
          value: _confirmCondition,
          onChanged: (val) => setState(() => _confirmCondition = val!),
          activeColor: const Color(0xFF756AB6),
        ),
        const SizedBox(height: 16),

       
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

Widget _summaryRow(String label, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label,
          style: const TextStyle(color: Color(0xFFAC87C5), fontSize: 14)),
      Flexible(
        child: Text(value,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.black, fontSize: 14)),
      ),
    ],
  );
}




  /// STEP 3 - Success Page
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

            // ✅ Subtitle
            const Text(
              "Your donation has been successfully\nprocessed and will make a real difference.",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFFAC87C5),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // ✅ Gradient button
            Container(
              width: double.infinity,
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
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Make Another Donation",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 6),
                    
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


  // --- UI HELPERS ---

  Widget _label(String text) {
    return Text(
      text,
      style:  TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Colors.grey[800],
        
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF756AB6), width: 0.5),
      ),
    );
  }

  Widget _styledTextField({
    String? initialValue,
    bool enabled = true,
  }) {
    return TextFormField(
      initialValue: initialValue,
      enabled: enabled,
      style: const TextStyle(color: Colors.black),
      decoration: _inputDecoration(),
    );
  }

  Widget _styledDropdown({
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: _inputDecoration(),
      items: items
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _styledCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF756AB6), width: 0.5),
      ),
      child: child,
    );
  }

  Widget _gradientButton(String text, VoidCallback onPressed) {
    return Container(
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
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
