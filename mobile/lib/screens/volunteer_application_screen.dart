import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../models/volunteer_model.dart';
import '../services/volunteer_service.dart';

class VolunteerApplicationScreen extends StatefulWidget {
  final Volunteer volunteer;
  final String userId;
  final String name;

  const VolunteerApplicationScreen({
    super.key,
    required this.volunteer,
    required this.userId,
    required this.name,
  });

  @override
  State<VolunteerApplicationScreen> createState() =>
      _VolunteerApplicationScreenState();
}

class _VolunteerApplicationScreenState
    extends State<VolunteerApplicationScreen> {
  final VolunteerService _service = VolunteerService();
  final _formKey = GlobalKey<FormState>();

  // form fields
  List<String> selectedSkills = [];
  String motivation = '';
  String additionalInfo = '';
  bool agreedToTerms = false;
  bool confirmAvailability = false;

  bool _submitted = false; // ✅ Track if form is submitted

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate() ||
        !agreedToTerms ||
        !confirmAvailability) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please complete all required fields.")),
      );
      return;
    }

    _formKey.currentState!.save();

    try {
      await _service.joinVolunteer(
        id: widget.volunteer.id,
        userId: widget.userId,
        name: widget.name,
        skills: selectedSkills,
        availability: widget.volunteer.date,
        motivation: motivation,
        additionalInfo: additionalInfo,
        agreedToTerms: agreedToTerms,
      );

      setState(() {
        _submitted = true; // ✅ show success screen
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to apply: $e")),
      );
    }
  }

  /// Format date nicely
  String _formatSmartDate(DateTime dt) {
    final now = DateTime.now();
    final tomorrow =
        DateTime(now.year, now.month, now.day).add(const Duration(days: 1));

    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return "Today";
    } else if (dt.year == tomorrow.year &&
        dt.month == tomorrow.month &&
        dt.day == tomorrow.day) {
      return "Tomorrow";
    } else {
      return DateFormat("EEE, MMM dd yyyy").format(dt);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted) return _buildSuccess(); // ✅ Show success if submitted

    final volunteer = widget.volunteer;

    return Scaffold(
      backgroundColor: const Color(0xFFFFE5E5),
      appBar: AppBar(
        title: const Text("Volunteer Application"),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF756AB6),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFF756AB6)),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20.h),

                // Skills
                Text("Skills & Qualifications",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: const Color(0xFF756AB6))),
                SizedBox(height: 4.h),
                Text("Tap relevant skills",
                    style: TextStyle(fontSize: 12.sp, color: Colors.black54)),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  children: volunteer.skills.map((skill) {
                    final selected = selectedSkills.contains(skill);
                    return FilterChip(
                      label: Text(skill, style: TextStyle(fontSize: 12.sp)),
                      selected: selected,
                      selectedColor:
                          const Color(0xFF756AB6).withOpacity(0.2),
                      checkmarkColor: const Color(0xFF756AB6),
                      onSelected: (val) {
                        setState(() {
                          val
                              ? selectedSkills.add(skill)
                              : selectedSkills.remove(skill);
                        });
                      },
                    );
                  }).toList(),
                ),
                SizedBox(height: 20.h),

                // Availability
                Text("Availability Confirmation",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: const Color(0xFF756AB6))),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF756AB6)),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.calendar_today,
                            color: Color(0xFF756AB6)),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            "${_formatSmartDate(volunteer.date)} • ${volunteer.duration}",
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.black87),
                          ),
                        ),
                      ]),
                      SizedBox(height: 12.h),
                      Row(children: [
                        Checkbox(
                          value: confirmAvailability,
                          onChanged: (val) =>
                              setState(() => confirmAvailability = val ?? false),
                          activeColor: const Color(0xFF756AB6),
                        ),
                        Expanded(
                          child: Text(
                            "I confirm I am available for the entire duration of this opportunity",
                            style: TextStyle(
                                fontSize: 12.sp, color: Colors.black87),
                          ),
                        )
                      ]),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // Motivation
                Text("Why do you want to volunteer?",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: const Color(0xFF756AB6))),
                SizedBox(height: 8.h),
                TextFormField(
                  decoration: InputDecoration(
                    hintText: "Please share your motivation...",
                    hintStyle: TextStyle(fontSize: 12.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide:
                          const BorderSide(color: Color(0xFF756AB6)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(
                          color: Color(0xFF756AB6), width: 2),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  style: TextStyle(fontSize: 12.sp),
                  maxLines: 3,
                  validator: (val) =>
                      val == null || val.isEmpty ? "Required" : null,
                  onSaved: (val) => motivation = val ?? '',
                ),
                SizedBox(height: 20.h),

                // Additional Info
                Text("Additional Information",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: const Color(0xFF756AB6))),
                SizedBox(height: 8.h),
                TextFormField(
                  decoration: InputDecoration(
                    hintText: "Any additional info or questions...",
                    hintStyle: TextStyle(fontSize: 12.sp),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide:
                          const BorderSide(color: Color(0xFF756AB6)),
                    ),
                  ),
                  style: TextStyle(fontSize: 12.sp),
                  maxLines: 2,
                  onSaved: (val) => additionalInfo = val ?? '',
                ),
                SizedBox(height: 10.h),

                // Terms
                Row(children: [
                  Checkbox(
                    value: agreedToTerms,
                    onChanged: (val) =>
                        setState(() => agreedToTerms = val ?? false),
                    activeColor: const Color(0xFF756AB6),
                  ),
                  Expanded(
                    child: Text("I agree to the volunteer terms and conditions",
                        style: TextStyle(fontSize: 12.sp)),
                  ),
                ]),
                SizedBox(height: 20.h),

                // Submit Button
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
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: ElevatedButton(
                    onPressed: _submitApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                    ),
                    child: const Text("Submit",
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ Success Screen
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
                "Thank You for Applying!",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF756AB6),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              const Text(
                "Your application has been submitted \nsuccessfully and will be reviewed by the staff.",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFAC87C5),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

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
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text(
                    "Back to Volunteer Opportunities",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
}
