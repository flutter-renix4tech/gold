import 'package:aspire_tech/core/helper/dio/failure/failure.dart';
import 'package:aspire_tech/core/helper/dio/end_points/end_points.dart';
import 'package:aspire_tech/features/home/model/banner.dart';
import 'package:aspire_tech/features/home/model/banners_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

part 'banners_state.dart';

/// Cubit for managing banners state
class BannersCubit extends Cubit<BannersState> {
  BannersCubit() : super(BannersInitial());

  /// Fetch banners from API
  Future<void> fetchBanners() async {
    try {
      emit(BannersLoading());

      print('═══════════════════════════════════════════════════════');
      print('🚀 BannersCubit: بدء جلب البانرات من API');
      print('   URL: ${EndPoints.bannersUrl}');
      print('═══════════════════════════════════════════════════════');
      print('');

      // Use Dio with PrettyDioLogger for terminal logging (like DioHelper)
      final dio = Dio(
        BaseOptions(
          baseUrl: '',
          receiveDataWhenStatusError: true,
          validateStatus: (status) => status! < 500,
        ),
      );

      // Add PrettyDioLogger interceptor for terminal printing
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

      final response = await dio.get(
        EndPoints.bannersUrl,
        options: Options(
          method: 'GET',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      print('═══════════════════════════════════════════════════════');
      print('✅ BannersCubit: تم استلام الاستجابة بنجاح');
      print('   Status Code: ${response.statusCode}');
      print('═══════════════════════════════════════════════════════');
      print('');

      if (response.statusCode == 200 && response.data != null) {
        final bannersResponse = BannersResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (bannersResponse.status && bannersResponse.data.isNotEmpty) {
          emit(
            BannersSuccess(
              banners: bannersResponse.data,
            ),
          );
        } else {
          emit(
            BannersError(
              message: bannersResponse.message.isNotEmpty
                  ? bannersResponse.message
                  : 'فشل في جلب بيانات البانرات',
            ),
          );
        }
      } else {
        emit(
          BannersError(
            message: 'فشل في الاتصال بالخادم',
          ),
        );
      }
    } on DioException catch (e) {
      final failure = ServerFailure.fromdioExp(e);
      emit(BannersError(message: failure.message));
    } catch (e) {
      emit(
        BannersError(
          message: 'حدث خطأ غير متوقع: ${e.toString()}',
        ),
      );
    }
  }

  /// Refresh banners
  Future<void> refreshBanners() async {
    await fetchBanners();
  }
}

