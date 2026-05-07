import 'package:dio/dio.dart';
import '../models/burnout_risk.dart';
import '../models/conflict_zone.dart';
import '../models/environmental_influence.dart';
import '../models/recommendation.dart';
import 'api_client.dart';

class AIService {
  final ApiClient _api;

  AIService(this._api);

  Future<BurnoutRiskResponse?> getBurnoutRisk() async {
    try {
      final response = await _api.dio.get('/api/ai/burnout-risk');
      return BurnoutRiskResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<ConflictZoneResponse?> getConflictZones() async {
    try {
      final response = await _api.dio.get('/api/ai/conflict-zones');
      return ConflictZoneResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<EnvironmentalInfluenceResponse?> getEnvironmentalInfluences() async {
    try {
      final response = await _api.dio.get('/api/ai/environmental-influences');
      return EnvironmentalInfluenceResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<RecommendationResponse?> getRecommendations() async {
    try {
      final response = await _api.dio.get('/api/ai/recommendations');
      return RecommendationResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> fetchAllAI() async {
    await Future.wait([
      getBurnoutRisk(),
      getConflictZones(),
      getEnvironmentalInfluences(),
      getRecommendations(),
    ]);
  }
}
