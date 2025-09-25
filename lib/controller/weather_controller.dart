import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather.dart';

class WeatherController {
  static const String apiKey = "3e36b3e7b1264d328e873024252009";
  static const String baseUrl = "http://api.weatherapi.com/v1/current.json";
  static const String _favoritesKey = 'favorites'; // مفتاح التخزين

  final List<Weather> _favorites = [];

  List<Weather> get favorites => _favorites;

  WeatherController() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getString(_favoritesKey);

      if (favoritesJson != null) {
        final List<dynamic> favoritesList = json.decode(favoritesJson);
        _favorites.clear();
        _favorites.addAll(
          favoritesList.map((item) => Weather.fromMap(item)).toList(),
        );
      }
    } catch (e) {
      print('Error loading favorites: $e');
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = json.encode(
        _favorites.map((weather) => weather.toJson()).toList(),
      );
      await prefs.setString(_favoritesKey, favoritesJson);
    } catch (e) {
      print('Error saving favorites: $e');
    }
  }

  Future<Weather?> getWeather(String city) async {
    final url = Uri.parse("$baseUrl?key=$apiKey&q=$city&aqi=no");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return Weather.fromJson(jsonDecode(response.body));
    } else {
      return null;
    }
  }

  void updateCityNotes(String cityName, String newNotes) {
    final index = _favorites.indexWhere((w) => w.city == cityName);
    if (index != -1) {
      _favorites[index] = _favorites[index].copyWith(notes: newNotes);
      _saveFavorites();
    }
  }

  String getCityNotes(String cityName) {
    final city = _favorites.firstWhere(
      (w) => w.city == cityName,
      orElse: () => Weather(
        city: '',
        country: '',
        temperature: 0,
        condition: '',
        icon: '',
        notes: '',
      ),
    );
    return city.notes;
  }

  void addToFavorites(Weather weather) {
    if (!_favorites.any((w) => w.city == weather.city)) {
      _favorites.add(weather);
      _saveFavorites();
    }
  }

  void removeFromFavorites(String city) {
    _favorites.removeWhere((w) => w.city == city);
    _saveFavorites();
  }
}
