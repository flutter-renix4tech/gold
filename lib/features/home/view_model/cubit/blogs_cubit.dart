import 'package:aspire_tech/core/helper/dio/failure/failure.dart';
import 'package:aspire_tech/core/helper/dio/end_points/end_points.dart';
import 'package:aspire_tech/features/home/model/blog.dart';
import 'package:aspire_tech/features/home/model/blogs_response.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

part 'blogs_state.dart';

/// Cubit for managing blogs state
class BlogsCubit extends Cubit<BlogsState> {
  BlogsCubit() : super(BlogsInitial());

  /// Fetch blogs from API
  Future<void> fetchBlogs() async {
    try {
      emit(BlogsLoading());

      print('═══════════════════════════════════════════════════════');
      print('🚀 BlogsCubit: بدء جلب المقالات من API');
      print('   URL: ${EndPoints.blogsUrl}');
      print('═══════════════════════════════════════════════════════');
      print('');

      // Use Dio with PrettyDioLogger for terminal logging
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
        EndPoints.blogsUrl,
        options: Options(
          method: 'GET',
          headers: {
            'Accept': 'application/json',
          },
        ),
      );

      print('═══════════════════════════════════════════════════════');
      print('✅ BlogsCubit: تم استلام الاستجابة بنجاح');
      print('   Status Code: ${response.statusCode}');
      print('═══════════════════════════════════════════════════════');
      print('');

      if (response.statusCode == 200 && response.data != null) {
        final blogsResponse = BlogsResponse.fromJson(
          response.data as Map<String, dynamic>,
        );

        if (blogsResponse.status && blogsResponse.data.isNotEmpty) {
          emit(
            BlogsSuccess(
              blogs: blogsResponse.data,
            ),
          );
        } else {
          emit(
            BlogsError(
              message: blogsResponse.message.isNotEmpty
                  ? blogsResponse.message
                  : 'فشل في جلب بيانات المقالات',
            ),
          );
        }
      } else {
        emit(
          BlogsError(
            message: 'فشل في الاتصال بالخادم',
          ),
        );
      }
    } on DioException catch (e) {
      final failure = ServerFailure.fromdioExp(e);
      emit(BlogsError(message: failure.message));
    } catch (e) {
      emit(
        BlogsError(
          message: 'حدث خطأ غير متوقع: ${e.toString()}',
        ),
      );
    }
  }

  /// Refresh blogs
  Future<void> refreshBlogs() async {
    await fetchBlogs();
  }
}

