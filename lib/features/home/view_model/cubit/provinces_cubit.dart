import 'package:aspire_tech/core/helper/dio/failure/failure.dart';
import 'package:aspire_tech/core/helper/dio/end_points/end_points.dart';
import 'package:aspire_tech/features/home/model/province.dart';
import 'package:aspire_tech/features/home/model/provinces_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'provinces_state.dart';

/// Cubit for managing provinces and branches state
class ProvincesCubit extends Cubit<ProvincesState> {
  ProvincesCubit() : super(ProvincesInitial());

  /// Fetch provinces and branches from API
  Future<void> fetchProvinces() async {
    try {
      emit(ProvincesLoading());

      // Use Dio directly for external API (full URL)
      final dio = Dio();
      final response = await dio.get(
        EndPoints.provincesUrl,
        options: Options(
          method: 'GET',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final provincesResponse = ProvincesResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (provincesResponse.status && provincesResponse.data.isNotEmpty) {
          emit(
            ProvincesSuccess(
              provinces: provincesResponse.data,
            ),
          );
        } else {
          emit(
            ProvincesError(
              message: provincesResponse.message.isNotEmpty
                  ? provincesResponse.message
                  : 'فشل في جلب بيانات المحافظات والفروع',
            ),
          );
        }
      } else {
        emit(
          ProvincesError(
            message: 'فشل في الاتصال بالخادم',
          ),
        );
      }
    } on DioException catch (e) {
      final failure = ServerFailure.fromdioExp(e);
      emit(ProvincesError(message: failure.message));
    } catch (e) {
      emit(
        ProvincesError(
          message: 'حدث خطأ غير متوقع: ${e.toString()}',
        ),
      );
    }
  }

  /// Refresh provinces and branches
  Future<void> refreshProvinces() async {
    await fetchProvinces();
  }
}

