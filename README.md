#Posts App - Flutter
A Flutter mobile application that displays a list of posts from JSONPlaceholder API with advanced features like read status tracking, timer functionality, and local storage persistence.

#Features

#Posts List View: Display posts fetched from the JSONPlaceholder API
#Mark as Read: Posts change from light yellow to white background when clicked
#Timer Functionality: Each post has an individual timer that:

Starts when the item appears on screen
Pauses when scrolled out of view
Pauses when navigating to detail screen
Resumes from where it paused


#Random Timer Duration: Each post gets assigned a random timer (10s, 20s, or 25s)
#Local Storage:
Displays cached data immediately on app launch
Syncs with API in the background
Persists read status and timer progress

#Detail Screen: View full post details when clicked
Error Handling: Comprehensive error handling with retry functionality
Refresh:refresh the posts list

#Architecture
lib/
├── main.dart                      # App entry point
├── models/
│   └── post_model.dart           # Post data model
├── services/
│   ├── api_service.dart          # API communication layer
│   └── storage_service.dart      # Local storage operations
├── screens/
│   ├── posts_list_screen.dart    # Main posts list screen
│   └── post_detail_screen.dart   # Post detail screen
└── widgets/
    └── post_list_item.dart       # Reusable post list item widget


#Dependencies
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0                      # HTTP requests
  shared_preferences: ^2.2.2        # Local storage
  visibility_detector: ^0.4.0+2     # Scroll visibility detection


#Getting Started
Prerequisites
Flutter SDK (3.0.0 or higher)
Dart SDK (3.0.0 or higher)
Android Studio / VS Code with Flutter extensions
An Android/iOS emulator or physical device


#Project Structure Details
Models
post_model.dart: Data model for posts with JSON serialization/deserialization

Services
api_service.dart: Handles all API calls to JSONPlaceholder
fetchPosts(): Fetches all posts
fetchPostById(id): Fetches a single post by ID
storage_service.dart: Manages local data persistence
savePosts(): Save posts to SharedPreferences
loadPosts(): Load posts from SharedPreferences
updatePost(): Update a single post
clearPosts(): Clear all cached data

Screens
posts_list_screen.dart: Main screen displaying the posts list
Loads from cache first
Syncs with API in background
Handles pull-to-refresh
Manages timer updates

post_detail_screen.dart: Detail view for individual posts
Fetches detailed post data
Displays title and description
Error handling with retry

Widgets
post_list_item.dart: Reusable widget for each post item
Visibility detection for timer control
Color changes based on read status
Timer display with icon

API Endpoints
The app uses JSONPlaceholder API:
Base URL: https://jsonplaceholder.typicode.com
All Posts: /posts
Single Post: /posts/{postId}

Timer Configuration
Random timer durations can be modified in post_model.dart:


UI/UX Features
Color Scheme
Unread Posts: Light yellow background (Colors.yellow[100])
Read Posts: White background (Colors.white)
Primary Color: Blue (Colors.blue)

Visual Indicators
Timer icon with progress display
Loading indicators during data fetch
Error screens with retry buttons


Error Handling
The app includes comprehensive error handling:

Network Errors:
Displays error message
Provides retry button
Falls back to cached data


Storage Errors:
Logs errors to console
Continues operation with API data


Empty States:
"No posts available" message
Guidance for user actions



#Screens
Posts List Screen
Displays all posts in a scrollable list
Shows timer progress for each post
Visual distinction between read/unread posts
Loading indicator in app bar during sync


Post Detail Screen
Full post title and description
Post ID and User ID display
Error handling with retry option
Back navigation

Data Flow
App Launch:
Load cached data from SharedPreferences
Display cached data immediately
Fetch fresh data from API in background
Merge API data with cached data (preserve read status & timers)
Update UI and storage


Post Click:
Pause timer
Mark post as read
Update local storage
Navigate to detail screen
Resume timer when back to list


Scrolling:
Pause timers for items scrolled out of view
Resume timers when items reappear
Auto-save timer progress periodically

#Installation
1.Clone the repository
git clone <repository-url>
   cd posts_app

2.Install dependencies
flutter pub get

3.Run the app
flutter run
