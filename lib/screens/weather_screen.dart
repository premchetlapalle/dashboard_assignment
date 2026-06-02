import 'package:flutter/material.dart';

import '../models/weather_model.dart';

class WeatherScreen extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final WeatherModel? weather;
  final VoidCallback onRetry;

  const WeatherScreen({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.weather,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const _LoadingView(title: 'Loading Weather...');
    }

    if (errorMessage != null && weather == null) {
      return _ErrorView(
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    if (weather == null) {
      return const _EmptyView(message: 'No weather data available');
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LocationHeader(weather: weather!),
            const SizedBox(height: 14),
            _MainWeatherCard(weather: weather!),
            const SizedBox(height: 14),
            const Text('Hourly Forecast', style: _sectionStyle),
            const SizedBox(height: 10),
            _HourlyForecast(weather: weather!),
            const SizedBox(height: 14),
            const Text("Today's Details", style: _sectionStyle),
            const SizedBox(height: 10),
            _DetailsGrid(weather: weather!),
            const SizedBox(height: 14),
            const Row(
              children: [
                Expanded(
                  child: Text('7-Day Forecast', style: _sectionStyle),
                ),
                Text(
                  'View All',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SevenDayForecast(weather: weather!),
          ],
        ),
      ),
    );
  }
}

class _LocationHeader extends StatelessWidget {
  final WeatherModel weather;

  const _LocationHeader({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.location_on, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'New Delhi, India',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        // Text(
        //   weather.time.isNotEmpty ? weather.time : 'Live',
        //   style: const TextStyle(color: Colors.white60, fontSize: 11),
        // ),
      ],
    );
  }
}

class _MainWeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const _MainWeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    final condition = _weatherText(weather.weatherCode);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff0EA5E9),
            Color(0xff2563EB),
            Color(0xff0F172A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny, color: Colors.yellowAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                condition,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.wb_sunny_rounded,
                color: Colors.yellowAccent,
                size: 58,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${weather.temperature.toStringAsFixed(1)}°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 52,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Feels like 37°',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MainSmallInfo(
                icon: Icons.air,
                title: 'Wind',
                value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
              ),
              const _MainSmallInfo(
                icon: Icons.navigation,
                title: 'Direction',
                value: 'SE',
              ),
              const _MainSmallInfo(
                icon: Icons.wb_twilight,
                title: 'Sunrise',
                value: '5:24 AM',
              ),
              const _MainSmallInfo(
                icon: Icons.nightlight_round,
                title: 'Sunset',
                value: '7:12 PM',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MainSmallInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _MainSmallInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 9),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyForecast extends StatelessWidget {
  final WeatherModel weather;

  const _HourlyForecast({required this.weather});

  @override
  Widget build(BuildContext context) {
    final hours = ['Now', '10 AM', '11 AM', '12 PM', '1 PM', '2 PM'];

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return Container(
            width: 66,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: _smallCardDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hours[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  index == 3 ? Icons.cloud : Icons.wb_sunny,
                  color: index == 3 ? Colors.white : Colors.yellowAccent,
                  size: 18,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(weather.temperature + index).toStringAsFixed(0)}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailsGrid extends StatelessWidget {
  final WeatherModel weather;

  const _DetailsGrid({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _DetailCard(
                icon: Icons.water_drop_outlined,
                title: 'Humidity',
                value: '${weather.humidity}%',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailCard(
                icon: Icons.compress,
                title: 'Pressure',
                value: '${weather.pressure.toStringAsFixed(0)} hPa',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DetailCard(
                icon: Icons.visibility_outlined,
                title: 'Visibility',
                value: '${weather.visibility.toStringAsFixed(0)} km',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _DetailCard(
                icon: Icons.wb_sunny_outlined,
                title: 'UV Index',
                value: weather.uvIndex.toStringAsFixed(0),
                bottomText: 'Very High',
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _DetailCard(
                icon: Icons.air,
                title: 'Air Quality',
                value: '42',
                bottomText: 'Good',
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: _DetailCard(
                icon: Icons.grain,
                title: 'Pollen',
                value: 'Low',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? bottomText;

  const _DetailCard({
    required this.icon,
    required this.title,
    required this.value,
    this.bottomText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.all(10),
      decoration: _smallCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 15),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54, fontSize: 9),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          if (bottomText != null) ...[
            const SizedBox(height: 4),
            Text(
              bottomText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.greenAccent, fontSize: 9),
            ),
          ],
        ],
      ),
    );
  }
}

class _SevenDayForecast extends StatelessWidget {
  final WeatherModel weather;

  const _SevenDayForecast({required this.weather});

  @override
  Widget build(BuildContext context) {
    final days = ['Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon'];

    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cloudy = index == 3 || index == 4;

          return Container(
            width: 62,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: _smallCardDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  days[index],
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                ),
                const SizedBox(height: 8),
                Icon(
                  cloudy ? Icons.cloud : Icons.wb_sunny,
                  color: cloudy ? Colors.white : Colors.yellowAccent,
                  size: 18,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(weather.temperature + index - 1).toStringAsFixed(0)}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(weather.temperature - 8).toStringAsFixed(0)}°',
                  style: const TextStyle(color: Colors.white54, fontSize: 10),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

BoxDecoration _smallCardDecoration() {
  return BoxDecoration(
    color: const Color(0xff0B4A8F).withOpacity(0.75),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: Colors.white10),
  );
}

String _weatherText(int code) {
  if (code == 0) return 'Clear Sky';
  if (code == 1 || code == 2 || code == 3) return 'Sunny';
  if (code >= 45 && code <= 48) return 'Foggy';
  if (code >= 51 && code <= 67) return 'Rainy';
  if (code >= 80 && code <= 82) return 'Showers';
  if (code >= 95) return 'Thunderstorm';
  return 'Sunny';
}

const TextStyle _sectionStyle = TextStyle(
  color: Colors.white,
  fontSize: 15,
  fontWeight: FontWeight.bold,
);

BoxDecoration _boxDecoration() {
  return BoxDecoration(
    gradient: const LinearGradient(
      colors: [
        Color(0xff032B64),
        Color(0xff074DA5),
        Color(0xff052B5F),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: Colors.white12),
  );
}

class _LoadingView extends StatelessWidget {
  final String title;

  const _LoadingView({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        Text(
        message,
        style: const TextStyle(color: Colors.redAccent, fontSize: 20),
      ),
      const SizedBox(height: 12),
    ],
    ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String message;

  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}