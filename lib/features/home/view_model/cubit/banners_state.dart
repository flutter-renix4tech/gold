part of 'banners_cubit.dart';

/// Base state for banners
abstract class BannersState {}

/// Initial state
class BannersInitial extends BannersState {}

/// Loading state
class BannersLoading extends BannersState {}

/// Success state with banners data
class BannersSuccess extends BannersState {
  final List<Banner> banners;

  BannersSuccess({required this.banners});
}

/// Error state
class BannersError extends BannersState {
  final String message;

  BannersError({required this.message});
}

