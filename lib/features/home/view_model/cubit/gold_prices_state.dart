part of 'gold_prices_cubit.dart';

/// Base state for gold prices
sealed class GoldPricesState {}

/// Initial state
final class GoldPricesInitial extends GoldPricesState {}

/// Loading state
final class GoldPricesLoading extends GoldPricesState {}

/// Success state with data
final class GoldPricesSuccess extends GoldPricesState {
  final GoldPricesData data;
  final DateTime lastUpdateTime;

  GoldPricesSuccess({
    required this.data,
    DateTime? lastUpdateTime,
  }) : lastUpdateTime = lastUpdateTime ?? DateTime.now();
}

/// Error state
final class GoldPricesError extends GoldPricesState {
  final String message;

  GoldPricesError({required this.message});
}
