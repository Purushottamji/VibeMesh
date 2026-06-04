import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'other_user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B14), // Unified Deep Dark Base
      appBar: AppBar(
        backgroundColor: const Color(0xFF13111C),
        elevation: 0,
        titleSpacing: 16,
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04), // Modern frosted search bar
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
          ),
          child: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            cursorColor: const Color(0xFF6C63FF),
            onChanged: (value) {
              authProvider.searchUsers(value.trim());
            },
            decoration: InputDecoration(
              hintText: "Search users...",
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 15,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: Colors.white.withOpacity(0.4),
                size: 22,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: authProvider.isSearching
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : authProvider.searchResults.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _searchController.text.isEmpty
                        ? Icons.manage_search_rounded
                        : Icons.sentiment_dissatisfied_rounded,
                    size: 56,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _searchController.text.isEmpty
                        ? "Search for your friends! 🔍"
                        : "No users found 😕",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: authProvider.searchResults.length,
              itemBuilder: (context, index) {
                final searchedUser = authProvider.searchResults[index];
                bool isFollowing = searchedUser['isFollowing'] ?? false;

                return StatefulBuilder(
                  builder: (context, setStateItem) {
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF13111C), // Matching card style
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OtherUserProfileScreen(
                                userId: searchedUser['id'],
                              ),
                            ),
                          );
                        },
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white.withOpacity(0.05),
                          backgroundImage:
                              (searchedUser['profilePic'] != null &&
                                  searchedUser['profilePic'] != "")
                              ? NetworkImage(searchedUser['profilePic'])
                              : null,
                          child:
                              (searchedUser['profilePic'] == null ||
                                  searchedUser['profilePic'] == "")
                              ? Icon(
                                  Icons.person_rounded,
                                  color: Colors.white.withOpacity(0.5),
                                )
                              : null,
                        ),
                        title: Text(
                          searchedUser['username'] ?? "User",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(
                            searchedUser['bio'] ?? "No bio yet.",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        trailing: SizedBox(
                          height: 34,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: isFollowing
                                  ? null
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF6C63FF),
                                        Color(0xFF4B45B6),
                                      ],
                                    ),
                              border: isFollowing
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () async {
                                bool success = await authProvider.toggleFollow(
                                  searchedUser['id'],
                                );
                                if (success) {
                                  setStateItem(() {
                                    isFollowing = !isFollowing;
                                  });
                                }
                              },
                              child: Text(
                                isFollowing ? "Following" : "Follow",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isFollowing
                                      ? Colors.white.withOpacity(0.6)
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
