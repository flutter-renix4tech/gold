part of 'provinces_cubit.dart';

/// Base state for provinces
abstract class ProvincesState {}

/// Initial state
class ProvincesInitial extends ProvincesState {}

/// Loading state
class ProvincesLoading extends ProvincesState {}

/// Success state with provinces data
class ProvincesSuccess extends ProvincesState {
  final List<Province> provinces;

  ProvincesSuccess({required this.provinces});
}

/// Error state
class ProvincesError extends ProvincesState {
  final String message;

  ProvincesError({required this.message});
}

