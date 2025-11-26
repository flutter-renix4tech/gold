import 'package:aspire_tech/core/helper/dio/failure/failure.dart';
import 'package:aspire_tech/core/helper/dio/end_points/end_points.dart';
import 'package:aspire_tech/features/home/model/latest_prices_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'latest_prices_state.dart';

/// Cubit for managing latest prices state
class LatestPricesCubit extends Cubit<LatestPricesState> {
  LatestPricesCubit() : super(LatestPricesInitial());

  /// Fetch latest prices from API
  Future<void> fetchLatestPrices() async {
    try {
      emit(LatestPricesLoading());

      // Use Dio directly for external API (full URL)
      final dio = Dio();
      final response = await dio.get(
        EndPoints.latestPricesUrl,
        options: Options(
          method: 'GET',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final latestPricesResponse = LatestPricesResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (latestPricesResponse.status && latestPricesResponse.goldData != null) {
          emit(
            LatestPricesSuccess(
              data: latestPricesResponse.goldData!,
              lastUpdateTime: DateTime.now(),
            ),
          );
        } else {
          emit(
            LatestPricesError(
              message: latestPricesResponse.message.isNotEmpty
                  ? latestPricesResponse.message
                  : 'فشل في جلب بيانات آخر الأسعار',
            ),
          );
        }
      } else {
        emit(
          LatestPricesError(
            message: 'فشل في الاتصال بالخادم',
          ),
        );
      }
    } on DioException catch (e) {
      final failure = ServerFailure.fromdioExp(e);
      emit(LatestPricesError(message: failure.message));
    } catch (e) {
      emit(
        LatestPricesError(
          message: 'حدث خطأ غير متوقع: ${e.toString()}',
        ),
      );
    }
  }

  /// Refresh latest prices
  Future<void> refreshLatestPrices() async {
    await fetchLatestPrices();
  }
}

