import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/proceeds_report_model.dart';
import '../services/proceeds_report_service.dart';

class ProceedsReportScreen extends StatefulWidget {
  const ProceedsReportScreen({super.key});

  @override
  State<ProceedsReportScreen> createState() => _ProceedsReportScreenState();
}

class _ProceedsReportScreenState extends State<ProceedsReportScreen> {
  String selectedOrphanage = "all";
  DateTime selectedMonth = DateTime.now();
  Future<ProceedsReport>? _reportFuture;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  void _loadReport() {
    final monthStr = DateFormat("yyyy-MM").format(selectedMonth);
    setState(() {
      _reportFuture = ProceedsReportService()
          .fetchReport(monthStr, orphanageId: selectedOrphanage);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE5E5),
      body: FutureBuilder<ProceedsReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF756AB6)));
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: Text("No report data available"));
          }

          final report = snapshot.data!;
          final summary = report.monthlySummary;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Month Picker
                const Text("Month",
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF756AB6))),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedMonth,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      helpText: "Select Month",
                      fieldLabelText: "Month",
                    );
                    if (picked != null) {
                      setState(() => selectedMonth = picked);
                      _loadReport();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                          color: const Color(0xFF756AB6), width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat("MMMM yyyy").format(selectedMonth),
                            style: const TextStyle(color: Color(0xFF756AB6))),
                        const Icon(Icons.calendar_today,
                            size: 18, color: Color(0xFF756AB6)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

               
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _boxDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Monthly Summary",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF756AB6),
                              fontSize: 16)),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildSummaryCard(
                            "Total Donations",
                            "₱${summary.totalDonations.toStringAsFixed(2)}",
                          ),
                          const SizedBox(width: 12),
                          _buildSummaryCard(
                              "Number of Donors", "${summary.donorCount}"),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildSummaryCard(
                              "Needs Fulfilled",
                              "${summary.needsFulfilled}/${summary.needsTotal}"),
                          const SizedBox(width: 12),
                          _buildSummaryCard("In-Kind Donations",
                              "${summary.inKindItemsCount} items"),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _boxDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Donation Breakdown",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF756AB6),
                              fontSize: 16)),
                      const SizedBox(height: 20),
                      if (report.donationBreakdown.isEmpty)
                        const Text("No donations available",
                            style: TextStyle(color: Colors.black54)),
                      ...report.donationBreakdown.map(
                        (b) => _buildProgressRow(
                          b.label,
                          b.amount.toDouble(),
                          b.max.toDouble(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _boxDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Impact Report",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF756AB6),
                              fontSize: 16)),
                      const SizedBox(height: 20),
                      _buildImpactCard("School Supplies",
                          "Provided educational materials for 500 children"),
                      _buildImpactCard("Healthcare",
                          "Funded medical checkups for 250 children."),
                      _buildImpactCard("Food Program",
                          "Supplied nutritious meals for the entire month"),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF756AB6), width: 1),
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: _boxDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.black54, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF756AB6))),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(String label, dynamic amountRaw, dynamic maxRaw) {
    
    final double amount = (amountRaw is int)
        ? amountRaw.toDouble()
        : (amountRaw is double ? amountRaw : 0.0);

    final double max = (maxRaw is int)
        ? maxRaw.toDouble()
        : (maxRaw is double ? maxRaw : 0.0);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.black54)),
            Text("₱${amount.toStringAsFixed(2)}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.black54)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: max > 0 ? (amount / max).clamp(0, 1) : 0,
          backgroundColor: const Color(0xFFFFE5E5),
          color: const Color(0xFF756AB6),
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildImpactCard(String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFAC87C5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Color(0xFF756AB6))),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
