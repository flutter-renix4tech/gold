import 'package:aspire_tech/core/helper/dio/failure/failure.dart';
import 'package:aspire_tech/core/helper/dio/end_points/end_points.dart';
import 'package:aspire_tech/features/home/model/gold_prices_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'gold_prices_state.dart';

/// Cubit for managing gold prices state
class GoldPricesCubit extends Cubit<GoldPricesState> {
  GoldPricesCubit() : super(GoldPricesInitial());

  /// Fetch gold prices from API
  Future<void> fetchGoldPrices() async {
    try {
      emit(GoldPricesLoading());

      // Use Dio directly for external API (full URL)
      final dio = Dio();
      final response = await dio.get(
        EndPoints.goldKaratPricesUrl,
        options: Options(
          method: 'GET',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final goldPricesResponse = GoldPricesResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (goldPricesResponse.status && goldPricesResponse.data != null) {
          emit(
            GoldPricesSuccess(
              data: goldPricesResponse.data!,
              lastUpdateTime: DateTime.now(),
            ),
          );
        } else {
          emit(
            GoldPricesError(
              message: goldPricesResponse.message.isNotEmpty
                  ? goldPricesResponse.message
                  : 'فشل في جلب بيانات أسعار الذهب',
            ),
          );
        }
      } else {
        emit(
          GoldPricesError(
            message: 'فشل في الاتصال بالخادم',
          ),
        );
      }
    } on DioException catch (e) {
      final failure = ServerFailure.fromdioExp(e);
      emit(GoldPricesError(message: failure.message));
    } catch (e) {
      emit(
        GoldPricesError(
          message: 'حدث خطأ غير متوقع: ${e.toString()}',
        ),
      );
    }
  }

  /// Refresh gold prices
  Future<void> refreshGoldPrices() async {
    await fetchGoldPrices();
  }
}
