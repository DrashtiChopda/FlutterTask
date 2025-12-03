// models/post_model.dart

class Post {
  final int id;
  final int userId;
  final String title;
  final String body;
  bool isRead;
  int timerDuration; // in seconds
  int currentTimer; // current timer value

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isRead = false,
    required this.timerDuration,
    required this.currentTimer,
  });

  // Convert JSON to Post object
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      body: json['body'],
      isRead: false,
      timerDuration: _getRandomTimer(),
      currentTimer: 0,
    );
  }

  // Convert Post object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'isRead': isRead,
      'timerDuration': timerDuration,
      'currentTimer': currentTimer,
    };
  }

  // Generate random timer (10, 20, or 25 seconds)
  static int _getRandomTimer() {
    final timers = [10, 20, 25];
    return timers[DateTime.now().millisecond % 3];
  }

  // Create a copy with updated values
  Post copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    bool? isRead,
    int? timerDuration,
    int? currentTimer,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      timerDuration: timerDuration ?? this.timerDuration,
      currentTimer: currentTimer ?? this.currentTimer,
    );
  }
}