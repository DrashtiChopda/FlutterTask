// screens/posts_list_screen.dart

import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../widgets/post_list_item.dart';
import 'post_detail_screen.dart';

class PostsListScreen extends StatefulWidget {
  const PostsListScreen({Key? key}) : super(key: key);

  @override
  State<PostsListScreen> createState() => _PostsListScreenState();
}

class _PostsListScreenState extends State<PostsListScreen> {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Post> _posts = [];
  bool _isLoading = false;
  bool _isLoadingFromCache = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // First, load from local storage
    await _loadFromCache();

    // Then, fetch from API in background
    await _fetchFromApi();
  }

  Future<void> _loadFromCache() async {
    try {
      final cachedPosts = await _storageService.loadPosts();
      if (cachedPosts != null && cachedPosts.isNotEmpty) {
        setState(() {
          _posts = cachedPosts;
          _isLoadingFromCache = false;
        });
      } else {
        setState(() {
          _isLoadingFromCache = false;
        });
      }
    } catch (e) {
      print('Error loading from cache: $e');
      setState(() {
        _isLoadingFromCache = false;
      });
    }
  }

  Future<void> _fetchFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final posts = await _apiService.fetchPosts();

      // Merge with cached data to preserve read status and timers
      final mergedPosts = _mergePosts(posts);

      setState(() {
        _posts = mergedPosts;
        _isLoading = false;
      });

      // Save to local storage
      await _storageService.savePosts(_posts);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });

      // If we have no cached data, show error
      if (_posts.isEmpty) {
        _showErrorSnackBar(_errorMessage!);
      }
    }
  }

  List<Post> _mergePosts(List<Post> newPosts) {
    if (_posts.isEmpty) return newPosts;

    return newPosts.map((newPost) {
      final existingPost = _posts.firstWhere(
        (p) => p.id == newPost.id,
        orElse: () => newPost,
      );

      return newPost.copyWith(
        isRead: existingPost.isRead,
        timerDuration: existingPost.timerDuration,
        currentTimer: existingPost.currentTimer,
      );
    }).toList();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: _fetchFromApi,
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _handlePostTap(Post post) async {
    // Mark as read
    final updatedPost = post.copyWith(isRead: true);
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index != -1) {
      setState(() {
        _posts[index] = updatedPost;
      });
      // Update in storage
      await _storageService.updatePost(updatedPost);
    }

    // Navigate to detail screen
    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PostDetailScreen(post: updatedPost),
        ),
      );
    }
  }

  Future<void> _handleTimerUpdate(Post post) async {
    final index = _posts.indexWhere((p) => p.id == post.id);
    if (index != -1) {
      _posts[index] = post;
      // Periodically save to storage (every 5 seconds to avoid too many writes)
      if (post.currentTimer % 5 == 0) {
        await _storageService.updatePost(post);
      }
    }
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _posts = [];
    });
    await _fetchFromApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _handleRefresh,
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingFromCache && _posts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading posts...'),
          ],
        ),
      );
    }

    if (_posts.isEmpty && _errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 60,
              ),
              const SizedBox(height: 16),
              Text(
                'Error',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _fetchFromApi,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_posts.isEmpty) {
      return const Center(
        child: Text('No posts available'),
      );
    }

    return ListView.builder(
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        return PostListItem(
          post: _posts[index],
          onTap: _handlePostTap,
          onTimerUpdate: _handleTimerUpdate,
        );
      },
    );
  }
}