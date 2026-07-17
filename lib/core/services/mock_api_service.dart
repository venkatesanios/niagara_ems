import 'package:dio/dio.dart';

class MockApiService {
  Future<Response> get(String path) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return Response(
      requestOptions: RequestOptions(path: path),
      data: {'message': 'Success'},
      statusCode: 200,
    );
  }

  Future<Response> post(String path, {dynamic data}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Response(
      requestOptions: RequestOptions(path: path),
      data: data,
      statusCode: 201,
    );
  }
}
