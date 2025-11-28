import 'package:flutter/material.dart';

/// Service for managing continuous scroll animation
class ScrollService {
  final ScrollController scrollController;

  ScrollService({required this.scrollController});

  /// Start continuous scrolling animation
  void startContinuousScroll() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController
            .animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(seconds: 20),
          curve: Curves.linear,
        )
            .then((_) {
          if (scrollController.hasClients) {
            scrollController.jumpTo(0);
            startContinuousScroll();
          }
        });
      } else {
        startContinuousScroll();
      }
    });
  }

  /// Dispose resources
  void dispose() {
    scrollController.dispose();
  }
}





