part of 'latest_prices_cubit.dart';

/// Base state for latest prices
sealed class LatestPricesState {}

/// Initial state
final class LatestPricesInitial extends LatestPricesState {}

/// Loading state
final class LatestPricesLoading extends LatestPricesState {}

/// Success state with data
final class LatestPricesSuccess extends LatestPricesState {
  final LatestPriceData data;
  final DateTime lastUpdateTime;

  LatestPricesSuccess({
    required this.data,
    DateTime? lastUpdateTime,
  }) : lastUpdateTime = lastUpdateTime ?? DateTime.now();
}

/// Error state
final class LatestPricesError extends LatestPricesState {
  final String message;

  LatestPricesError({required this.message});
}














