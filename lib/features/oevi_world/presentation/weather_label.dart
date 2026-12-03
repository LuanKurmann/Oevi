import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Lokalisierter Name eines Wetters.
String weatherLabel(AppLocalizations l10n, WeatherCondition weather) =>
    switch (weather) {
      WeatherCondition.clear => l10n.weatherClear,
      WeatherCondition.cloudy => l10n.weatherCloudy,
      WeatherCondition.fog => l10n.weatherFog,
      WeatherCondition.rain => l10n.weatherRain,
      WeatherCondition.thunderstorm => l10n.weatherThunderstorm,
      WeatherCondition.snow => l10n.weatherSnow,
    };
