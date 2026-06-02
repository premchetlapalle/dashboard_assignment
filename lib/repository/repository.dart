import 'package:dashboard_assignment/flutter_env.dart';
import 'package:dashboard_assignment/models/crypto_model.dart';
import 'package:dashboard_assignment/models/news_model.dart';
import 'package:dashboard_assignment/models/weather_model.dart';
import 'package:dashboard_assignment/services/api_service.dart';

class DashboardRepository {
  final ApiService _apiService = ApiService();

  Future<List<CryptoModel>> getCryptos() async {
    try {
      final response = await _apiService.get(
        'https://api.coingecko.com/api/v3/coins/markets'
            '?vs_currency=usd'
            '&order=market_cap_desc'
            '&per_page=20'
            '&page=1'
            '&sparkline=false'
            '&price_change_percentage=24h',
      );

      return (response as List)
          .map((e) => CryptoModel.fromJson(e))
          .toList();
    } catch (e) {
      throw Exception('Failed to load crypto data');
    }
  }

  Future<WeatherModel> getWeather() async {
    try {
      final response = await _apiService.get(
        'https://api.open-meteo.com/v1/forecast'
            '?latitude=28.6139'
            '&longitude=77.2090'
            '&current=temperature_2m,relative_humidity_2m,surface_pressure,visibility,uv_index,weather_code,wind_speed_10m'
            '&current_weather=true',
      );

      return WeatherModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load weather data');
    }
  }

  Future<List<NewsModel>> getNews() async {
    try {
      final response = await _apiService.get(
        ApiString.newsApi,
      );

      final List results = response['results'] ?? [];

      return results.where((e) {
        final title = e['title'];
        final imageUrl = e['image_url'];

        return title != null &&
            title.toString().trim().isNotEmpty &&
            imageUrl != null &&
            imageUrl.toString().trim().isNotEmpty &&
            imageUrl.toString().startsWith('http');
      }).map((e) {
        return NewsModel.fromJson(e);
      }).toList();
    } catch (e) {
      throw Exception('Failed to load news data');
    }
  }
}