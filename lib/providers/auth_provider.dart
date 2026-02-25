import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  Patient? _currentPatient;
  String? _mobileNumber;
  bool _isLoading = false;

  Patient? get currentPatient => _currentPatient;
  String? get mobileNumber => _mobileNumber;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentPatient != null;

  AuthProvider() {
    _checkToken();
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null) {
      // Decode patient metadata from token or hit a /me endpoint
      // For now, assume authenticated based on token existence
      _currentPatient = Patient(
        id: 'P_from_token',
        name: 'User',
        mobile: 'Unknown',
      );
      notifyListeners();
    }
  }

  void setMobileNumber(String number) {
    _mobileNumber = number;
    notifyListeners();
  }

  Future<bool> sendOtp(String number) async {
    _isLoading = true;
    notifyListeners();

    try {
      setMobileNumber(number);
      // NOTE: This endpoint wasn't specified in the API list. Assuming /patient/auth/request-otp exists
      final response = await ApiService.postRequest('/auth/send-otp', {
        'mobile': number,
      });

      _isLoading = false;
      notifyListeners();
      return response.statusCode == 200;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    if (_mobileNumber == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      // NOTE: This endpoint wasn't specified in the API list. Assuming /patient/auth/verify-otp exists
      final response = await ApiService.postRequest('/auth/verify-otp', {
        'mobile': _mobileNumber,
        'otp': otp,
      });

      print(response.body);

      if (response.statusCode == 200) {
        final jsondata = jsonDecode(response.body);
        final token = jsondata['data']['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);

        final user = jsondata['data']['user'];

        _currentPatient = Patient(
          id: user['id'] ?? 'P1001',
          name: user['name'] ?? 'John Doe',
          mobile: _mobileNumber!,
        );

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('OTP Verification Error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');

    _currentPatient = null;
    _mobileNumber = null;
    notifyListeners();
  }
}
