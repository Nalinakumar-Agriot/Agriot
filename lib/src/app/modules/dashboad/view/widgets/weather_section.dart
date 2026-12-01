import 'package:flutter/material.dart';
import '../../model/dashboard_data.dart';

class WeatherSection extends StatelessWidget {
  final DashboardData? data;
  const WeatherSection({super.key, this.data});

  @override
  Widget build(BuildContext context) {
    final weather = data?.weather ?? const DashboardWeather();
    final current = weather.current;
    final forecast = weather.forecast;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E141432),
            blurRadius: 18,
            spreadRadius: -10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(current),
          const SizedBox(height: 8),
          _buildCurrentWeather(current),
          const SizedBox(height: 8),
          _buildForecastStrip(forecast),
        ],
      ),
    );
  }

  Widget _buildHeader(DashboardCurrentWeather current) => Row(
    children: [
      Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE0F2FE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          _getWeatherIcon(current.iconClass),
          size: 21,
          color: const Color(0xFF0284C7),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weather Forecast & Analytics',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF12172B),
              ),
            ),
            Text(
              current.location.isEmpty
                  ? 'Madurai, Tamil Nadu'
                  : current.location,
              style: const TextStyle(fontSize: 11, color: Color(0xFF8790B3)),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildCurrentWeather(DashboardCurrentWeather current) => Row(
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${current.temp.toInt()}°C',
            style: const TextStyle(
              fontSize: 16,
              height: 0,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          Text(
            '${current.condition} · Feels like ${current.feelsLike.toInt()}°C',
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
      const Spacer(),
      _buildWeatherMeta('💧', '${current.humidity}%', 'Humidity'),
      const SizedBox(width: 12),
      _buildWeatherMeta('🌬️', '${current.windSpeed}', 'Wind'),
    ],
  );

  Widget _buildWeatherMeta(String icon, String value, String label) => Column(
    children: [
      Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: Color.fromARGB(255, 43, 46, 51),
            ),
          ),
        ],
      ),
      // const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    ],
  );

  Widget _buildForecastStrip(List<DashboardForecastDay> forecast) => SizedBox(
    height: 80,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: forecast.isEmpty ? 7 : forecast.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final dayData = forecast.isNotEmpty && i < forecast.length
            ? forecast[i]
            : null;
        final label = dayData?.label ?? days[i];
        final high = dayData?.tempHigh.toInt() ?? 33;
        final low = dayData?.tempLow.toInt() ?? 24;
        final rain = dayData?.rainChance ?? 10;
        final icon = dayData?.iconClass ?? 'ri-cloudy-line';

        return Container(
          width: 68,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: i == 0
                ? const Color(0xFFE0F2FE).withValues(alpha: 0.5)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: i == 0
                  ? const Color(0xFF0284C7).withValues(alpha: 0.3)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: i == 0
                      ? const Color(0xFF0284C7)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 0),
              Text(
                _getWeatherEmoji(icon),
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 0),
              Text(
                '$high°',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              Text(
                '$low°',
                style: const TextStyle(
                  fontSize: 8,
                  color: Color.fromARGB(255, 29, 30, 32),
                ),
              ),
              Text(
                '💧$rain%',
                style: const TextStyle(fontSize: 8, color: Color(0xFF0284C7)),
              ),
            ],
          ),
        );
      },
    ),
  );
  IconData _getWeatherIcon(String iconClass) {
    switch (iconClass) {
      case 'ri-sun-line':
        return Icons.wb_sunny_outlined;
      case 'ri-cloudy-line':
        return Icons.cloud_outlined;
      case 'ri-rainy-line':
        return Icons.grain_outlined;
      case 'ri-thunderstorms-line':
        return Icons.thunderstorm_outlined;
      default:
        return Icons.cloud_outlined;
    }
  }

  String _getWeatherEmoji(String iconClass) {
    switch (iconClass) {
      case 'ri-sun-line':
        return '☀️';
      case 'ri-cloudy-line':
        return '☁️';
      case 'ri-rainy-line':
        return '🌧️';
      case 'ri-thunderstorms-line':
        return '⛈️';
      default:
        return '⛅';
    }
  }
}
