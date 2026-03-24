part of 'blogs_cubit.dart';

/// Base state for blogs
abstract class BlogsState {}

/// Initial state - no data loaded yet
class BlogsInitial extends BlogsState {}

/// Loading state - fetching blogs from API
class BlogsLoading extends BlogsState {}

/// Success state - blogs loaded successfully
class BlogsSuccess extends BlogsState {
  final List<Blog> blogs;

  BlogsSuccess({required this.blogs});
}

/// Error state - failed to load blogs
class BlogsError extends BlogsState {
  final String message;

  BlogsError({required this.message});
}

