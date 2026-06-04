import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class OtherUserProfileScreen extends StatefulWidget {
  final String userId;

  const OtherUserProfileScreen({super.key, required this.userId});

  @override
  State<OtherUserProfileScreen> createState() => _OtherUserProfileScreenState();
}

class _OtherUserProfileScreenState extends State<OtherUserProfileScreen> {
  bool _isFollowing = false;
  int _followerCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchOtherUserProfile(widget.userId);

      if (authProvider.selectedUserProfile != null) {
        setState(() {
          _isFollowing =
              authProvider.selectedUserProfile!['isFollowing'] ?? false;
          _followerCount =
              authProvider.selectedUserProfile!['followerCount'] ?? 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userProfile = authProvider.selectedUserProfile;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B14), // Premium Dark Engine Base
      appBar: AppBar(
        backgroundColor: const Color(0xFF13111C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          userProfile?['username'] ?? "Loading Profile...",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: authProvider.isLoadingProfile
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : userProfile == null
          ? Center(
              child: Text(
                "Failed to load user profile.",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 15,
                ),
              ),
            )
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // 1. Header Row (Avatar + Stats)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white.withOpacity(0.04),
                            backgroundImage:
                                (userProfile['profilePic'] != null &&
                                    userProfile['profilePic'] != "")
                                ? NetworkImage(userProfile['profilePic'])
                                : null,
                            child:
                                (userProfile['profilePic'] == null ||
                                    userProfile['profilePic'] == "")
                                ? Icon(
                                    Icons.person_rounded,
                                    size: 40,
                                    color: Colors.white.withOpacity(0.4),
                                  )
                                : null,
                          ),
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildStatColumn(
                                "Posts",
                                userProfile['postCount'] ?? 0,
                              ),
                              _buildStatColumn("Followers", _followerCount),
                              _buildStatColumn(
                                "Following",
                                userProfile['followingCount'] ?? 0,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // User Info / Bio
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userProfile['username'] ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          userProfile['bio'] ?? "No bio yet.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            height: 1.3,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Follow / Following Button Panel
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: _isFollowing
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFF6C63FF),
                                    Color(0xFF4B45B6),
                                  ],
                                ),
                          border: _isFollowing
                              ? Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                  width: 1.2,
                                )
                              : null,
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            bool success = await authProvider.toggleFollow(
                              widget.userId,
                            );
                            if (success) {
                              setState(() {
                                _isFollowing = !_isFollowing;
                                if (_isFollowing) {
                                  _followerCount++;
                                } else {
                                  _followerCount--;
                                }
                              });
                            }
                          },
                          child: Text(
                            _isFollowing ? "Following" : "Follow",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: _isFollowing
                                  ? Colors.white.withOpacity(0.6)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: Colors.white.withOpacity(0.06), height: 1),

                  // Media Gallery Section
                  userProfile['posts'] == null ||
                          (userProfile['posts'] as List).isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(60.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  size: 44,
                                  color: Colors.white.withOpacity(0.15),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "No posts yet 📸",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.25),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: (userProfile['posts'] as List).length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 2,
                                mainAxisSpacing: 2,
                              ),
                          itemBuilder: (context, index) {
                            final post = userProfile['posts'][index];

                            return InkWell(
                              onTap: () {
                                debugPrint("Clicked on post ID: ${post['id']}");
                              },
                              child: Container(
                                color: Colors.white.withOpacity(0.02),
                                child: Image.network(
                                  post['mediaUrl'] ?? '',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Icon(
                                        Icons.broken_image_rounded,
                                        color: Colors.white.withOpacity(0.15),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatColumn(String label, int count) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.4),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
