part of 'home_cubit.dart';

sealed class HomeState {}

final class HomeInitial extends HomeState {}

final class GetHomeDataLoading extends HomeState {}

final class GetHomeDataSuccess extends HomeState {}

final class GetHomeDataError extends HomeState {
  final String errMsg;

  GetHomeDataError({required this.errMsg});
}
