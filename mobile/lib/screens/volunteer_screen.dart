import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../models/volunteer_model.dart';
import '../services/volunteer_service.dart';
import 'volunteer_application_screen.dart';

class VolunteerScreen extends StatefulWidget {
  const VolunteerScreen({super.key});

  @override
  State<VolunteerScreen> createState() => _VolunteerScreenState();
}

class _VolunteerScreenState extends State<VolunteerScreen> {
  final VolunteerService _volunteerService = VolunteerService();
  late Future<List<Volunteer>> _volunteersFuture;
  String filterCategory = 'All';

  final List<String> categories = ['All', 'Education', 'Healthcare', 'Sports'];

  @override
  void initState() {
    super.initState();
    _fetchVolunteers();
  }

  void _fetchVolunteers({String? category}) {
    _volunteersFuture =
        _volunteerService.getAllVolunteers(category: category).catchError((e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching volunteers: $e')));
      return <Volunteer>[];
    });
  }

  void _applyFilter(String category) {
    setState(() {
      filterCategory = category;
    });
    _fetchVolunteers(category: category == 'All' ? null : category);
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
                  color: isSelected ? const Color(0xFFAC87C5) : Colors.white,
                  borderRadius: BorderRadius.circular(15.r),
                  border: Border.all(
                    color: const Color(0xFF756AB6),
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

  Widget buildVolunteerCard(Volunteer volunteer) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 3.h, horizontal: 16.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: const BorderSide(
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
                    volunteer.title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    volunteer.category,
                    style: TextStyle(color: Colors.black87, fontSize: 12.sp),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              volunteer.orphanageName,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),
            SizedBox(height: 8.h),
            Text(
              volunteer.description,
              style: TextStyle(fontSize: 13.sp, color: Colors.black87),
            ),
            SizedBox(height: 12.h),

           
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16.sp, color: Colors.grey[600]),
                SizedBox(width: 4.w),
                Text(
                  "${DateFormat('EEE, MMM d yyyy').format(volunteer.date)} • ${volunteer.duration}",
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ],
            ),

            SizedBox(height: 6.h),

           
            Row(
              children: [
                Icon(Icons.location_on, size: 16.sp, color: Colors.grey[600]),
                SizedBox(width: 4.w),
                Text(volunteer.location, style: TextStyle(fontSize: 12.sp)),
              ],
            ),

            SizedBox(height: 6.h),

            // ✅ Volunteers Joined
            Row(
              children: [
                Icon(Icons.people, size: 16.sp, color: Colors.grey[600]),
                SizedBox(width: 4.w),
                Text(
                  '${volunteer.volunteersJoined}/${volunteer.volunteersNeeded} volunteers',
                  style: TextStyle(fontSize: 12.sp),
                ),
              ],
            ),

            SizedBox(height: 12.h),

            // ✅ Skills chips
            Wrap(
              spacing: 6.w,
              children: volunteer.skills
                  .map((skill) => Chip(
                        label: Text(skill),
                        backgroundColor: Colors.purple[50],
                        labelStyle: TextStyle(fontSize: 12.sp),
                      ))
                  .toList(),
            ),

            SizedBox(height: 12.h),

            // ✅ Volunteer Button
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
                        builder: (context) => VolunteerApplicationScreen(
                          volunteer: volunteer,
                          userId: "USER123", // TODO: replace with actual user ID
                          name: "John Doe",  // TODO: replace with actual user name
                        ),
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
                    'Volunteer',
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
     
      backgroundColor: const Color(0xFFFFE5E5),
      // appBar: AppBar(
      //   title: const Text(
      //     'Volunteer Opportunities',
      //     style: TextStyle(
      //       fontWeight: FontWeight.bold,
      //       fontSize: 17,
      //     ),
      //   ),
      //   backgroundColor: const Color(0xFFFFE5E5),
      //   foregroundColor: const Color(0xFF756AB6),
      //   elevation: 0,
      // ),
      body: Column(
        children: [
          SizedBox(height: 10),
          _buildFilterBar(),
          SizedBox(height: 10),
          Expanded(
            
            child: FutureBuilder<List<Volunteer>>(
              
              future: _volunteersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                List<Volunteer> volunteers = snapshot.data ?? [];
                if (volunteers.isEmpty) {
                  return const Center(
                      child: Text('No volunteer opportunities found.'));
                }

                return ListView.builder(
                  itemCount: volunteers.length,
                  itemBuilder: (context, index) =>
                      buildVolunteerCard(volunteers[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
