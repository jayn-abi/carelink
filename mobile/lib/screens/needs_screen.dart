import 'package:facebook_replication/screens/donation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/need_model.dart';
import '../services/need_service.dart';

class NeedsScreen extends StatefulWidget {
  const NeedsScreen({super.key});

  @override
  State<NeedsScreen> createState() => _NeedsScreenState();
}

class _NeedsScreenState extends State<NeedsScreen> {
  final NeedService _needService = NeedService();
  late Future<List<Need>> _needsFuture;
  String filterCategory = 'All';
  final List<String> categories = ['All', 'Food', 'Education', 'Healthcare'];

  @override
  void initState() {
    super.initState();
    _fetchNeeds();
  }

  void _fetchNeeds() {
    _needsFuture = _needService.getAllNeeds().catchError((e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching needs: $e')));
      return <Need>[];
    });
  }

  void _applyFilter(String category) {
    setState(() {
      filterCategory = category;
    });
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: categories.map((cat) {
          bool isSelected = cat == filterCategory;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: GestureDetector(
              onTap: () => _applyFilter(cat),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                color: isSelected ? Color(0xFFAC87C5) : Colors.white,
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(
                  color: Color(0xFF756AB6), 
                  width: .5, 
                ),
              ),

                child: Text(
                  cat,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget buildNeedCard(Need need) {
    double progress = (need.amountReceived / need.targetAmount).clamp(0.0, 1.0);
    int percentFunded = (progress * 100).toInt();

    

    return Card(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 3.h, horizontal: 16.w),
      shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.r),
      side: BorderSide(
        color: Color(0xFF756AB6),
        width: .5,
      ),
    ),

      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Row(
              children: [
                Expanded(
                  child: Text(
                    need.title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
                if (need.isUrgent)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Urgent',
                      style: TextStyle(color: Colors.white, fontSize: 12.sp),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 4.h),

            
            Text(
              need.orphanageName,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 4.h),

            
            Text(
              need.category,
              style: TextStyle(fontSize: 12.sp, color: Colors.purple[200]),
            ),
            SizedBox(height: 12.h),

            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₱${need.amountReceived.toStringAsFixed(0)}'),
                Text('₱${need.targetAmount.toStringAsFixed(0)}'),
              ],
            ),
            SizedBox(height: 4.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8.h,
                backgroundColor: Colors.grey[300],
                color: Color(0xFF756AB6),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              '$percentFunded% funded',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            ),
            SizedBox(height: 12.h),

            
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
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DonationScreen(need: need),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  child: Text(
                    'Donate',
                    style: TextStyle(fontSize: 16.sp, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFFE5E5),
      // appBar: AppBar(
      //         title: const Text(
      //           'Orphanage Needs',
      //           style: TextStyle(
      //             fontWeight: FontWeight.bold, // or use your bold variable if defined
      //             fontSize: 17, // optional, adjust as needed
      //           ),
      //         ),
      //         backgroundColor: Color(0xFFFFE5E5),
      //         foregroundColor: Color(0xFF756AB6),
      //         elevation: 0,
      //       ),

      body: Column(
        
        children: [
          SizedBox(height: 10),
          _buildFilterBar(),
          SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Need>>(
              future: _needsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                List<Need> needs = snapshot.data ?? [];
                if (filterCategory != 'All') {
                  needs = needs.where((n) => n.category == filterCategory).toList();
                }
                if (needs.isEmpty) {
                  return const Center(child: Text('No needs found.'));
                }

                return ListView.builder(
                  itemCount: needs.length,
                  itemBuilder: (context, index) => buildNeedCard(needs[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
