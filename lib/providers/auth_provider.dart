import 'dart:io';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<dynamic> _searchResults = [];
  List<dynamic> get searchResults => _searchResults;
  bool _isSearching = false;
  bool get isSearching => _isSearching;

  Map<String, dynamic>? _selectedUserProfile;
  Map<String, dynamic>? get selectedUserProfile => _selectedUserProfile;
  bool _isLoadingProfile = false;
  bool get isLoadingProfile => _isLoadingProfile;

  // 1. Register User
  Future<bool> register(String username, String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      Response response = await _apiService.dio.post(
        '/auth/register',
        data: {"username": username, "email": email, "password": password},
      );

      if (response.data['success'] == true) {
        String token = response.data['token'];
        await _apiService.storage.write(key: "jwt_token", value: token);

        _user = UserModel.fromJson(response.data['user']);
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _handleError(e);
      return false;
    }
  }

  // 2. Login User
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      Response response = await _apiService.dio.post(
        '/auth/login',
        data: {"email": email, "password": password},
      );

      if (response.data['success'] == true) {
        String token = response.data['token'];
        await _apiService.storage.write(key: "jwt_token", value: token);

        _user = UserModel.fromJson(response.data['user']);
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _handleError(e);
      return false;
    }
  }


  Future<bool> checkAutoLogin() async {
    try {
      String? token = await _apiService.storage.read(key: "jwt_token");

      if (token != null && token.isNotEmpty) {
        try {
          Response response = await _apiService.dio.get('/users/me');
          if (response.data['success'] == true) {
            _user = UserModel.fromJson(response.data['user']);
          }
        } catch (e) {
          print(
            "💡 Profile fetch failed during auto-login, but token exists. Continuing...",
          );
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print("Auto login error: $e");
      return false;
    }
  }

  // 4. Logout
  Future<void> logout() async {
    await _apiService.storage.delete(key: "jwt_token");
    _user = null;
    notifyListeners();
  }

  // Helper Methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _handleError(dynamic e) {
    _isLoading = false;
    if (e is DioException && e.response != null) {
      _errorMessage = e.response?.data['message'] ?? "Something went wrong";
    } else {
      _errorMessage = "Cannot connect to server. Check your connection.";
    }
    notifyListeners();
  }


  Future<bool> updateProfile(
    String username,
    String bio,
    File? imageFile,
  ) async {
    try {
      String fileName = imageFile != null ? imageFile.path.split('/').last : "";

      FormData formData = FormData.fromMap({
        "username": username,
        "bio": bio,
        if (imageFile != null)
          "profilePic": await MultipartFile.fromFile(
            imageFile.path,
            filename: fileName,
          ),
      });

      Response response = await _apiService.dio.put(
        '/users/profile',
        data: formData,
      );

      if (response.data['success'] == true) {
        _user = UserModel.fromJson(response.data['user']);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print("Error updating profile: $e");
      return false;
    }
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      Response response = await _apiService.dio.get(
        '/users/search',
        queryParameters: {'query': query},
      );

      if (response.data['success'] == true) {
        _searchResults = response.data['users'] ?? [];
      }
    } catch (e) {
      print("Error searching users: $e");
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<bool> toggleFollow(String targetUserId) async {
    try {
      Response response = await _apiService.dio.post(
        '/users/$targetUserId/follow',
      );

      if (response.data['success'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      print("Error toggling follow: $e");
      return false;
    }
  }

  Future<void> fetchOtherUserProfile(String userId) async {
    _isLoadingProfile = true;
    _selectedUserProfile = null;
    notifyListeners();

    try {
      Response response = await _apiService.dio.get('/users/$userId/profile');

      if (response.data['success'] == true) {
        _selectedUserProfile = response.data['user'];
      }
    } catch (e) {
      print("Error fetching user profile: $e");
    } finally {
      _isLoadingProfile = false;
      notifyListeners();
    }
  }
}
