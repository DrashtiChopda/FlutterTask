// widgets/post_list_item.dart

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'dart:async';
import '../models/post_model.dart';

class PostListItem extends StatefulWidget {
  final Post post;
  final Function(Post) onTap;
  final Function(Post) onTimerUpdate;

  const PostListItem({
    Key? key,
    required this.post,
    required this.onTap,
    required this.onTimerUpdate,
  }) : super(key: key);

  @override
  State<PostListItem> createState() => _PostListItemState();
}

class _PostListItemState extends State<PostListItem> {
  Timer? _timer;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }

  void _startTimer() {
    if (_timer != null && _timer!.isActive) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (widget.post.currentTimer < widget.post.timerDuration) {
        setState(() {
          widget.post.currentTimer++;
        });
        widget.onTimerUpdate(widget.post);
      } else {
        _stopTimer();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    final bool isVisible = info.visibleFraction > 0.1;

    if (isVisible && !_isVisible) {
      // Item became visible
      _isVisible = true;
      _startTimer();
    } else if (!isVisible && _isVisible) {
      // Item became invisible
      _isVisible = false;
      _stopTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('post-${widget.post.id}'),
      onVisibilityChanged: _handleVisibilityChanged,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: 2,
        color: widget.post.isRead ? Colors.white : Colors.yellow[100],
        child: InkWell(
          onTap: () {
            _stopTimer();
            widget.onTap(widget.post);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.post.body,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Colors.blue,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.post.currentTimer}/${widget.post.timerDuration}s',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: widget.post.currentTimer >= widget.post.timerDuration
                            ? Colors.green
                            : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
