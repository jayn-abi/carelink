import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/orphanage_post_model.dart';
import '../services/orphanage_post_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final OrphanagePostService _postService = OrphanagePostService();
  late Future<List<OrphanagePost>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _postService.getAllPosts();
  }

  Widget buildOrphanagePostCard(OrphanagePost post) {
    SizedBox(height: 20);
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: avatar, name, timestamp
            Row(
              children: [
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.home, color: Colors.white),
                ),
                SizedBox(width: 8.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '2 hours ago', // TODO: calculate from post.createdAt
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.more_horiz),
              ],
            ),
            SizedBox(height: 8.h),

            // Content (from backend)
            Text(
              post.content,
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 8.h),

            // Post Image
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  post.imageUrl!,
                  height: 180.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
              SizedBox(height: 8.h),

            // Likes & comments count
            Row(
              children: [
                Text(
                  '${post.likes} likes',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Text(
                  '${post.comments.length} comments',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
            const Divider(),

            // Action buttons: Like, Comment
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton.icon(
                  onPressed: () {
                    // TODO: hook up like action
                  },
                  icon: Icon(Icons.thumb_up_off_alt, size: 18.sp),
                  label: Text('Like', style: TextStyle(fontSize: 14.sp)),
                ),
                TextButton.icon(
                  onPressed: () {
                    // TODO: hook up comment action
                  },
                  icon: Icon(Icons.comment_outlined, size: 18.sp),
                  label: Text('Comment', style: TextStyle(fontSize: 14.sp)),
                ),
              ],
            ),

            // Comments preview
            if (post.comments.isNotEmpty)
              Column(
                children: post.comments.map((c) {
                  return Container(
                    margin: EdgeInsets.only(top: 4.h),
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(c, style: TextStyle(fontSize: 13.sp)),
                  );
                }).toList(),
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
      body: FutureBuilder<List<OrphanagePost>>(
        future: _postsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return const Center(child: Text('No posts available.'));
          }
          return ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) =>
                buildOrphanagePostCard(posts[index]),
          );
        },
      ),
    );
  }
}
