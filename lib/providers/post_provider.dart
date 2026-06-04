import 'dart:io';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

class PostProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<dynamic> _posts = [];
  bool _isLoading = false;
  int _currentPage = 1;
  bool _hasMore = true;

  List<dynamic> get posts => _posts;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;

  Future<void> fetchPosts({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _posts = [];
      _hasMore = true;
    }

    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    if (!isRefresh) notifyListeners();

    try {
      Response response = await _apiService.dio.get(
        '/posts',
        queryParameters: {'page': _currentPage, 'limit': 10},
      );

      if (response.data['success'] == true) {
        List<dynamic> newPosts = response.data['data'];
        _posts.addAll(newPosts);

        _hasMore = response.data['hasMore'];
        if (_hasMore) _currentPage++;
      }
    } catch (e) {
      print("Error fetching posts: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadNewPost(String content, File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;

      FormData formData = FormData.fromMap({
        "content": content,
        "media": await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      Response response = await _apiService.dio.post(
        '/posts',
        data: formData,
      );

      if (response.statusCode == 201 || response.data['success'] == true) {
        fetchPosts(isRefresh: true);
        return true;
      }
      return false;
    } catch (e) {
      print("Error uploading post: $e");
      return false;
    }
  }

  Future<void> toggleLike(String postId) async {
    try {
      Response response = await _apiService.dio.post('/posts/$postId/like');

      if (response.data['success'] == true) {
        int index = _posts.indexWhere((post) => post['id'] == postId);
        if (index != -1) {
          bool isLikedCurrently = response.data['isLiked'];

          _posts[index]['isLiked'] = isLikedCurrently;
          if (isLikedCurrently) {
            _posts[index]['likesCount'] = (_posts[index]['likesCount'] ?? 0) + 1;
          } else {
            _posts[index]['likesCount'] = (_posts[index]['likesCount'] ?? 0) - 1;
          }
          notifyListeners();
        }
      }
    } catch (e) {
      print("Error toggling like: $e");
    }
  }

  Future<bool> addComment(String postId, String commentText) async {
    try {
      Response response = await _apiService.dio.post(
        '/posts/$postId/comment',
        data: {'text': commentText},
      );

      if (response.data['success'] == true) {
        int index = _posts.indexWhere((post) => post['id'] == postId);
        if (index != -1) {
          _posts[index]['commentsCount'] = (_posts[index]['commentsCount'] ?? 0) + 1;
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      print("Error adding comment: $e");
      return false;
    }
  }

  Future<List<dynamic>> fetchComments(String postId) async {
    try {
      Response response = await _apiService.dio.get('/posts/$postId/comments');
      if (response.data['success'] == true) {
        return response.data['comments'] ?? [];
      }
      return [];
    } catch (e) {
      print("Error fetching comments: $e");
      return [];
    }
  }
}