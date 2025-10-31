import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  final SharedPreferences prefs;
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this.prefs) {
    _loadSavedUser();
  }

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null && _user != null;

  void _loadSavedUser() {
    try {
      _token = prefs.getString('token');
      final userJson = prefs.getString('user');

      if (_token != null && userJson != null) {
        try {
          final decoded = jsonDecode(userJson) as Map<String, dynamic>;
          _user = User.fromJson(decoded);
        } catch (_) {
          // Si ancien format non JSON, on ignore
          _user = null;
        }
        ApiService.setToken(_token);
      }
    } catch (e) {
      print('Erreur lors du chargement de l\'utilisateur: $e');
      // En cas d'erreur, on efface les données corrompues
      prefs.remove('token');
      prefs.remove('user');
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Utiliser form-urlencoded pour compatibilité maximale avec Laravel
      final response = await ApiService.postForm(
        ApiConstants.login,
        {
          'email': email,
          'password': password,
        },
      );

      if (response['success'] == true) {
        _user = User.fromJson(response['data']['user']);
        _token = response['data']['token'];

        await prefs.setString('token', _token!);
        await prefs.setString('user', jsonEncode(response['data']['user']));

        ApiService.setToken(_token);

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Erreur de connexion';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String passwordConfirmation) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        ApiConstants.register,
        {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      if (response['success'] == true) {
        _user = User.fromJson(response['data']['user']);
        _token = response['data']['token'];

        await prefs.setString('token', _token!);
        await prefs.setString('user', jsonEncode(response['data']['user']));

        ApiService.setToken(_token);

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Erreur d\'inscription';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.post(ApiConstants.logout, {});
    } catch (e) {
      // Ignorer les erreurs de logout API
    }

    _user = null;
    _token = null;
    await prefs.remove('token');
    await prefs.remove('user');
    ApiService.setToken(null);
    notifyListeners();
  }
}