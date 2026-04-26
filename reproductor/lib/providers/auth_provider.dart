import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userName;
  String? _userEmail;
  int? _userId;
  bool _isDarkMode = false;
  bool _isLoading = false;

  String? get token => _token;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  int? get userId => _userId;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _init();
  }

  // Al iniciar, recuperamos TODO de la memoria local
  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _userName = prefs.getString('user_name');
    _userEmail = prefs.getString('user_email');
    _userId = prefs.getInt('user_id');
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    notifyListeners();
  }

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse('$API_URL/login');
    
    try {
      final response = await http.post(
        url,
        body: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['token'] != null) {
          _token = data['token'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', _token!);

          if (data['user'] != null) {
            _userId = data['user']['id'];
            _userName = data['user']['name'];
            _userEmail = data['user']['email']; // Asegúrate que Laravel mande el email

            // Guardamos en persistencia para que el perfil no salga vacío
            await prefs.setInt('user_id', _userId!);
            await prefs.setString('user_name', _userName!);
            await prefs.setString('user_email', _userEmail ?? '');
          }

          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      print('--- ERROR CRÍTICO EN PROVIDER: $e ---');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // LIMPIEZA TOTAL PARA CERRAR SESIÓN
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Borramos todas las llaves
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    
    // Reseteamos variables locales
    _token = null;
    _userName = null;
    _userEmail = null;
    _userId = null;
    
    notifyListeners();
  }
}