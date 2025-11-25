import 'package:aspire_tech/core/utils/app_strings/app_strings.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

abstract class Failure {
  final String message;

  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);

  factory ServerFailure.fromdioExp(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.cancel:
        return ServerFailure(AppStrings.serverFailureCancel.tr());

      case DioExceptionType.connectionTimeout:
        return ServerFailure(AppStrings.serverFailureTimeout.tr());

      case DioExceptionType.sendTimeout:
        return ServerFailure(AppStrings.serverFailureSendTimeout.tr());

      case DioExceptionType.receiveTimeout:
        return ServerFailure(AppStrings.serverFailureReceiveTimeout.tr());

      case DioExceptionType.badResponse:
        return ServerFailure(
          // dioException.response?.statusCode == 500 ||
          //         dioException.response?.statusCode == 502
          //     ? _handleError(statusCode: dioException.response?.statusCode)!
          //     :
          _handleError(
                statusCode: dioException.response?.statusCode,
                error: dioException.response?.data is String
                    ? dioException.response?.data
                    : dioException.response?.data['message'],
                mapError: dioException.response?.data['errors'],
              ) ??
              AppStrings.serverFailureDefault.tr(),
        );

      case DioExceptionType.connectionError:
        return ServerFailure(
          AppStrings.serverFailureNoInternet.tr(),
        );

      case DioExceptionType.unknown:
        return ServerFailure(
          AppStrings.serverFailureDefault.tr(),
        );
      default:
        return ServerFailure(
          AppStrings.serverFailureDefault.tr(),
        );
    }
  }
}

String? _handleError({
  int? statusCode,
  String? error,
  Map<String, dynamic>? mapError,
}) {
  //
  switch (statusCode) {
    case 400:
      return error;
    case 401:
      return error;
    case 403:
      return error ?? AppStrings.serverFailureInternalServer.tr();
    case 404:
      return error;
    case 422:
      return mapError == null
          ? error
          : mapError.containsKey('message')
              ? mapError['message'][0]
              : mapError.containsKey('password')
                  ? mapError['password'][0]
                  : mapError.containsKey('email')
                      ? mapError['email'][0]
                      : mapError.containsKey('phone')
                          ? mapError['phone'][0]
                          : AppStrings.serverFailureDefault.tr();
    case 500:
      return error ?? AppStrings.serverFailureInternalServer.tr();
    case 502:
      return AppStrings.serverFailureBadGateway.tr();
    default:
      return AppStrings.serverFailureDefault.tr();
  }
}
