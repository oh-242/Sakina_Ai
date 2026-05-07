import 'package:dio/dio.dart';
import '../models/metrics.dart';
import 'api_client.dart';

class MetricsService {
  final ApiClient _api;

  MetricsService(this._api);

  Future<MetricsResponse?> getMetrics() async {
    try {
      final response = await _api.dio.get('/api/metrics');
      return MetricsResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<MetricsResponse> updateMetrics(MetricsRequest request) async {
    final response = await _api.dio.put('/api/metrics', data: request.toJson());
    return MetricsResponse.fromJson(response.data);
  }
}
