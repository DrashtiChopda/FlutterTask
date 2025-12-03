// services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';

class StorageService {
  static const String _postsKey = 'cached_posts';

  // Save posts to local storage
  Future<void> savePosts(List<Post> posts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList =
          posts.map((post) => post.toJson()).toList();
      final String jsonString = json.encode(jsonList);
      await prefs.setString(_postsKey, jsonString);
    } catch (e) {
      throw Exception('Failed to save posts to local storage: $e');
    }
  }

  // Load posts from local storage
  Future<List<Post>?> loadPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_postsKey);

      if (jsonString == null || jsonString.isEmpty) {
        return null;
      }

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Post.fromJson(json)).toList();
    } catch (e) {
      print('Error loading posts from local storage: $e');
      return null;
    }
  }

  // Update a single post in storage
  Future<void> updatePost(Post updatedPost) async {
    try {
      final posts = await loadPosts();
      if (posts != null) {
        final index = posts.indexWhere((post) => post.id == updatedPost.id);
        if (index != -1) {
          posts[index] = updatedPost;
          await savePosts(posts);
        }
      }
    } catch (e) {
      throw Exception('Failed to update post in local storage: $e');
    }
  }

  // Clear all cached posts
  Future<void> clearPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_postsKey);
    } catch (e) {
      throw Exception('Failed to clear posts from local storage: $e');
    }
  }
}