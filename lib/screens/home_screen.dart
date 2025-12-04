// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/weather_service.dart';
import '../models/weather_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  late SharedPreferences _prefs;
  String? _lastCity;
  Weather? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLastCity();
  }

  Future<void> _loadLastCity() async {
    _prefs = await SharedPreferences.getInstance();
    _lastCity = _prefs.getString('last_city');
    if (_lastCity != null && _lastCity!.isNotEmpty) {
      _cityController.text = _lastCity!;
      _fetchWeather(_lastCity!);
    }
  }

  Future<void> _saveLastCity(String city) async {
    await _prefs.setString('last_city', city);
  }

  Future<void> _fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _weatherService.getWeather(city);
      if (data != null) {
        setState(() {
          _weather = Weather.fromJson(data);
          _isLoading = false;
        });
        _saveLastCity(city);
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Thời Tiết Hiện Tại"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText:
                    "Nhập tên thành phố (ví dụ: Hanoi, Ho Chi Minh City)",
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.location_city),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) _fetchWeather(value.trim());
              },
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (_cityController.text.trim().isNotEmpty) {
                  _fetchWeather(_cityController.text.trim());
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Vui lòng nhập tên thành phố!")),
                  );
                }
              },
              child: Text("Xem Thời Tiết"),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
            ),
            SizedBox(height: 30),

            // Dùng FutureBuilder hoặc hiển thị trực tiếp vì đã có trạng thái
            _isLoading
                ? CircularProgressIndicator()
                : _weather != null
                ? _buildWeatherInfo()
                : _lastCity == null
                ? Text(
                    "Nhập thành phố để xem thời tiết",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherInfo() {
    return Column(
      children: [
        Text(
          _weather!.cityName,
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Image.network(_weather!.iconUrl, width: 100, height: 100),
        Text(
          "${_weather!.temperature.toStringAsFixed(1)}°C",
          style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
        ),
        Text(
          _weather!.description[0].toUpperCase() +
              _weather!.description.substring(1),
          style: TextStyle(fontSize: 22, color: Colors.blueAccent),
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.water_drop, color: Colors.blue),
            SizedBox(width: 8),
            Text(
              "Độ ẩm: ${_weather!.humidity}%",
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ],
    );
  }
}
