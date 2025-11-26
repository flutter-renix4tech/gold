import 'package:aspire_tech/core/helper/secure_storage/cached/cached_variables.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'end_points/end_points.dart';

class DioHelper {
  DioHelper._();
  static DioHelper dioHelper = DioHelper._();
  factory DioHelper() => dioHelper;

  static late Dio dio;

  static Future init() async {
    dio = Dio(
      BaseOptions(
        baseUrl: EndPoints.goldKaratPricesUrl,
        receiveDataWhenStatusError: true,
        validateStatus: (status) => status! < 500,
        // followRedirects: false,
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );
  }

  Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': 'Bearer $token',
    };
    if (query != null) {
      query.addAll({"lang": CachedVariables.lang});
    }
    return await dio.get(
      url,
      queryParameters: query ?? {"lang": CachedVariables.lang},
    );
  }

  Future<Response> postDataWithFile({
    required String url,
    Map<String, dynamic>? query,
    dynamic data,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
      'Content-Type': 'multipart/form-data',
    };
    if (query != null) {
      query.addAll({"lang": CachedVariables.lang});
    }
    return await dio.post(
      url,
      queryParameters: query ?? {"lang": CachedVariables.lang},
      data: data,
    );
  }

  Future<Response> postData({
    required String url,
    Map<String, dynamic>? query,
    dynamic data,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
    };
    if (query != null) {
      query.addAll({"lang": CachedVariables.lang});
    }
    return await dio.post(
      url,
      queryParameters: query ?? {"lang": CachedVariables.lang},
      data: data,
    );
  }

  Future<Response> putData({
    required String url,
    dynamic data,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': 'Bearer $token',
    };
    if (query != null) {
      query.addAll({"lang": CachedVariables.lang});
    }
    return await dio.put(
      url,
      data: data,
      queryParameters: query ?? {"lang": CachedVariables.lang},
    );
  }

  Future<Response> deleteData({
    required String url,
    Map<String, dynamic>? query,
    dynamic data,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': 'Bearer $token',
    };
    if (query != null) {
      query.addAll({"lang": CachedVariables.lang});
    }
    return await dio.delete(
      url,
      queryParameters: query ?? {"lang": CachedVariables.lang},
      data: data,
    );
  }
}
