import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weatherapp/service/weather_service.dart';
import '../models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _weatherService = WeatherService("319490e9868a0d1de43a79702d61eb31");
  Weather? _weather;
  bool _isLoading = false;

  final List<String> _cities = [
    'London',
    'New York',
    'Paris',
    'Tokyo',
    'Sydney',
    'Dubai',
    'Amman'
  ];

  @override
  void initState() {
    super.initState();
    _fetchWeather('London');
  }

  void _fetchWeather(String cityName) async {
    if (cityName.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _weather = null;
    });

    try {
      final weather = await _weatherService.getWeather(cityName);
      setState(() {
        _weather = weather as Weather;
      });
    } catch (e) {
      setState(() {
        _weather = null;
      });
      print(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getWeatherAnimation(String? mainCondition) {
    if (mainCondition == null) {
      return 'assets/sun.json';
    }

    switch (mainCondition.toLowerCase()) {
      case 'thunderstorm':
      case 'tornado':
        return 'assets/storm.json';
      case 'drizzle':
      case 'rain':
      case 'shower rain':
        return 'assets/rain.json';
      case 'snow':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
      case 'sand':
      case 'ash':
      case 'squall':
        return 'assets/wind.json';
      case 'clear':
      case 'clouds':
        return 'assets/sun.json';
      default:
        return 'assets/sun.json';
    }
  }

  String _getWeatherText(String? mainCondition) {
    if (mainCondition == null) {
      return 'Sun';
    }

    switch (mainCondition.toLowerCase()) {
      case 'thunderstorm':
      case 'tornado':
      case 'snow':
        return 'Storm';
      case 'drizzle':
      case 'rain':
      case 'shower rain':
        return 'Rain';
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
      case 'sand':
      case 'ash':
      case 'squall':
        return 'Wind';
      case 'clear':
      case 'clouds':
        return 'Sun';
      default:
        return 'Sun';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/background.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Weather Teller',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Enter location for weather information',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 50),
                Autocomplete<String>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return _cities;
                    }
                    return _cities.where((String option) {
                      return option
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase());
                    });
                  },
                  onSelected: (String selection) {
                    _fetchWeather(selection);
                  },
                  fieldViewBuilder: (BuildContext context,
                      TextEditingController textEditingController,
                      FocusNode focusNode,
                      VoidCallback onFieldSubmitted) {
                    return TextField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        labelText: 'Enter or select city',
                        labelStyle: const TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: const BorderSide(
                              color: Colors.white, width: 2.0),
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (value) {
                        _fetchWeather(value);
                      },
                    );
                  },
                ),
                const SizedBox(height: 50),
                _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : _weather != null
                    ? Column(
                  children: [
                    Text(
                      _weather!.cityName,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black54,
                            offset: Offset(2.0, 2.0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Lottie.asset(_getWeatherAnimation(
                        _weather!.mainCondition)),
                    const SizedBox(height: 10),
                    Text(
                      '${_weather!.temperature.round()} °C',
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 8.0,
                            color: Colors.black45,
                            offset: Offset(1.0, 1.0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _getWeatherText(_weather!.mainCondition),
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 8.0,
                            color: Colors.black45,
                            offset: Offset(1.0, 1.0),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                    : const Text(
                  "No weather data found for this city.",
                  style:
                  TextStyle(fontSize: 18, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
