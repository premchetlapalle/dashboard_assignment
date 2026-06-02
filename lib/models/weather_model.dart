class WeatherModel {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final String time;

  final int humidity;
  final double pressure;
  final double visibility;
  final double uvIndex;

  const WeatherModel({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.time,
    required this.humidity,
    required this.pressure,
    required this.visibility,
    required this.uvIndex,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final currentWeather = json['current_weather'] ?? {};
    final current = json['current'] ?? {};

    return WeatherModel(
      temperature: (currentWeather['temperature'] ??
          current['temperature_2m'] ??
          0)
          .toDouble(),
      windSpeed: (currentWeather['windspeed'] ??
          current['wind_speed_10m'] ??
          0)
          .toDouble(),
      weatherCode: currentWeather['weathercode'] ??
          current['weather_code'] ??
          0,
      time: currentWeather['time'] ?? current['time'] ?? '',
      humidity: current['relative_humidity_2m'] ?? 32,
      pressure: (current['surface_pressure'] ?? 1002).toDouble(),
      visibility: ((current['visibility'] ?? 10000) / 1000).toDouble(),
      uvIndex: (current['uv_index'] ?? 8).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'windspeed': windSpeed,
      'weathercode': weatherCode,
      'time': time,
      'humidity': humidity,
      'pressure': pressure,
      'visibility': visibility,
      'uv_index': uvIndex,
    };
  }
}