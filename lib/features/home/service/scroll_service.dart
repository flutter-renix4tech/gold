import 'package:flutter/material.dart';

/// Service for managing continuous scroll animation
class ScrollService {
  final ScrollController scrollController;
  bool _isScrolling = true;

  ScrollService({required this.scrollController});

  /// Start continuous scrolling animation
  void startContinuousScroll() {
    _isScrolling = true;
    _animateScroll();
  }

  void _animateScroll() {
    if (!_isScrolling) return;
    
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients && _isScrolling) {
        scrollController
            .animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(seconds: 20),
          curve: Curves.linear,
        )
            .then((_) {
          if (scrollController.hasClients && _isScrolling) {
            scrollController.jumpTo(0);
            _animateScroll();
          }
        });
      } else if (_isScrolling) {
        _animateScroll();
      }
    });
  }

  /// Stop continuous scrolling animation
  void stopContinuousScroll() {
    _isScrolling = false;
  }

  /// Resume continuous scrolling animation
  void resumeContinuousScroll() {
    if (!_isScrolling) {
      startContinuousScroll();
    }
  }

  /// Dispose resources
  void dispose() {
    _isScrolling = false;
    scrollController.dispose();
  }
}





