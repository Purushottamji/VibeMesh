import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Provider.of<PostProvider>(
        context,
        listen: false,
      ).fetchPosts(isRefresh: true);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        Provider.of<PostProvider>(context, listen: false).fetchPosts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF13111C),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.add,
            color: Colors.white,
            size: 24,
          ),
          onPressed: () {
            print("Add New");
          },
        ),
        title: Text(
          "VibeMesh",
          style: GoogleFonts.lobster(
            fontWeight: FontWeight.w300,
            fontSize: 28,
            color: Colors.white,
            letterSpacing: 1.0,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: Colors.white,
              size: 26,
            ),
            onPressed: () {
              print("Notification clicked");
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF6C63FF),
        backgroundColor: const Color(0xFF1A1726),
        onRefresh: () => postProvider.fetchPosts(isRefresh: true),
        child: postProvider.posts.isEmpty && postProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              )
            : ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount:
                    postProvider.posts.length + (postProvider.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == postProvider.posts.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                    );
                  }

                  final post = postProvider.posts[index];
                  final user = post['User'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFF13111C),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white.withOpacity(0.05),
                            backgroundImage:
                                (user['profilePic'] != null &&
                                    user['profilePic'] != "")
                                ? CachedNetworkImageProvider(user['profilePic'])
                                : null,
                            child:
                                (user['profilePic'] == null ||
                                    user['profilePic'] == "")
                                ? Icon(
                                    Icons.person_rounded,
                                    color: Colors.white.withOpacity(0.5),
                                    size: 22,
                                  )
                                : null,
                          ),
                          title: Text(
                            user['username'],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.more_horiz_rounded,
                              color: Colors.white70,
                            ),
                            onPressed: () {},
                          ),
                        ),

                        if (post['mediaUrl'] != null && post['mediaUrl'] != "")
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 500),
                            color: Colors.black12,
                            child: CachedNetworkImage(
                              imageUrl: post['mediaUrl'],
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: 250,
                                color: Colors.white.withOpacity(0.02),
                                child: const Center(
                                  child: SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF6C63FF),
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                height: 200,
                                color: Colors.white.withOpacity(0.02),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.broken_image_rounded,
                                        color: Colors.white.withOpacity(0.3),
                                        size: 36,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Image unavailable",
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.3),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  post['isLiked'] == true
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 26,
                                  color: post['isLiked'] == true
                                      ? Colors.redAccent
                                      : Colors.white.withOpacity(0.9),
                                ),
                                onPressed: () {
                                  Provider.of<PostProvider>(
                                    context,
                                    listen: false,
                                  ).toggleLike(post['id']);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 23,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                onPressed: () {
                                  _showCommentsBottomSheet(context, post['id']);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.send_outlined,
                                  size: 23,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 2,
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(
                                  text: "${user['username']}   ",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                TextSpan(text: post['content'] ?? ""),
                              ],
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Text(
                            post['createdAt'].toString().substring(0, 10),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.35),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  void _showCommentsBottomSheet(BuildContext context, String postId) {
    final TextEditingController commentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF13111C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final postProvider = Provider.of<PostProvider>(context);

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.65,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Comments",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(color: Colors.white.withOpacity(0.06)),
                    Expanded(
                      child: FutureBuilder<List<dynamic>>(
                        future: Provider.of<PostProvider>(
                          context,
                          listen: false,
                        ).fetchComments(postId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF6C63FF),
                              ),
                            );
                          }
                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return Center(
                              child: Text(
                                "No comments yet. Be the first to comment!",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                ),
                              ),
                            );
                          }

                          final comments = snapshot.data!;
                          return ListView.builder(
                            itemCount: comments.length,
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              final user = comment['User'] ?? {};

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4.0,
                                ),
                                child: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.05,
                                    ),
                                    backgroundImage:
                                        (user['profilePic'] != null &&
                                            user['profilePic'] != "")
                                        ? CachedNetworkImageProvider(
                                            user['profilePic'],
                                          )
                                        : null,
                                    child:
                                        (user['profilePic'] == null ||
                                            user['profilePic'] == "")
                                        ? Icon(
                                            Icons.person_rounded,
                                            size: 16,
                                            color: Colors.white.withOpacity(
                                              0.5,
                                            ),
                                          )
                                        : null,
                                  ),
                                  title: Text(
                                    user['username'] ?? "Anonymous",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 2.0),
                                    child: Text(
                                      comment['text'] ??
                                          comment['content'] ??
                                          "",
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    Divider(color: Colors.white.withOpacity(0.06)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: commentController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            cursorColor: const Color(0xFF6C63FF),
                            decoration: InputDecoration(
                              hintText: "Add a comment...",
                              hintStyle: TextStyle(
                                color: Colors.white.withOpacity(0.35),
                                fontSize: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.04),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Color(0xFF8A84FF),
                          ),
                          onPressed: () async {
                            final text = commentController.text.trim();
                            if (text.isNotEmpty) {
                              bool success = await postProvider.addComment(
                                postId,
                                text,
                              );
                              if (success) {
                                commentController.clear();
                                setModalState(() {});
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
