import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../models/prescription.dart';
import '../models/medical_history.dart';
import '../models/consent_request.dart';
import '../services/api_service.dart';

class DashboardProvider with ChangeNotifier {
  // Dynamic Data
  Appointment? _currentAppointment;
  List<Appointment> _availableClinics = [];
  List<Prescription> _prescriptions = [];
  List<MedicalHistory> _history = [];
  List<ConsentRequest> _consentRequests = [];

  int _currentServingToken = 0;
  int _estimatedWaitTimeMinutes = 0;
  bool _isLoading = false;

  // Getters
  Appointment? get currentAppointment => _currentAppointment;
  List<Appointment> get availableClinics => _availableClinics;
  List<Prescription> get prescriptions => _prescriptions;
  List<MedicalHistory> get history => _history;
  List<ConsentRequest> get consentRequests => _consentRequests;

  int get currentServingToken => _currentServingToken;
  int get estimatedWaitTimeMinutes => _estimatedWaitTimeMinutes;
  bool get isLoading => _isLoading;

  DashboardProvider() {
    _initData();
  }

  Future<void> _initData() async {
    await fetchClinics();
    await fetchActiveAppointment();
    await fetchPrescriptions();
    await fetchMedicalHistory(
      'currentUserPhone',
    ); // Should come from AuthProvider or shared_prefs
    await fetchConsentRequests();
  }

  // --- API Methods ---

  Future<void> fetchClinics({double? lat, double? lng}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final queryParams = <String, String>{};
      if (lat != null) queryParams['lat'] = lat.toString();
      if (lng != null) queryParams['lng'] = lng.toString();

      final response = await ApiService.getRequest(
        '/clinics',
        queryParams: queryParams,
      );
      print('clinic' + response.body);
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _availableClinics = data
            .map((json) => Appointment.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error fetching clinics: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> bookAppointment(
    String clinicId, {
    String? doctorId,
    String? reason,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final body = {
        'clinicId': clinicId,
        if (doctorId != null) 'doctorId': doctorId,
        if (reason != null) 'reason': reason,
      };

      final response = await ApiService.postRequest('/appointments', body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchActiveAppointment(); // Refresh current appt
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Error booking appointment: $e');
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> cancelAppointment(String appointmentId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.deleteRequest(
        '/appointments/$appointmentId',
      );
      if (response.statusCode == 200) {
        _currentAppointment = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Error canceling appointment: $e');
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> fetchActiveAppointment() async {
    try {
      final response = await ApiService.getRequest('/appointments/active');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data != null && data.isNotEmpty) {
          // API might return `{ appointment: {...}, patientsAhead: 2 }` based on standard patterns
          final apptJson = data['appointment'] ?? data;
          _currentAppointment = Appointment.fromJson(apptJson);

          _currentServingToken = data['currentServingToken'] ?? 0;
          final patientsAhead = data['patientsAhead'] ?? 0;
          _estimatedWaitTimeMinutes = patientsAhead * 5;
        } else {
          _currentAppointment = null;
        }
      } else {
        _currentAppointment = null;
      }
    } catch (e) {
      print('Error fetching active appointment: $e');
    }
    notifyListeners();
  }

  Future<void> fetchPrescriptions() async {
    try {
      final response = await ApiService.getRequest('/prescriptions');
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _prescriptions = data
            .map((json) => Prescription.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error fetching prescriptions: $e');
    }
    notifyListeners();
  }

  Future<void> fetchMedicalHistory(String phone) async {
    try {
      final response = await ApiService.getRequest('/history/$phone');
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _history = data.map((json) => MedicalHistory.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching medical history: $e');
    }
    notifyListeners();
  }

  Future<void> fetchConsentRequests() async {
    try {
      final response = await ApiService.getRequest('/consent');
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _consentRequests = data
            .map((json) => ConsentRequest.fromJson(json))
            .toList();
      }
    } catch (e) {
      print('Error fetching consent requests: $e');
    }
    notifyListeners();
  }

  Future<bool> updateConsentStatus(String id, String actionStr) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.patchRequest('/consent/$id', {
        'action': actionStr,
      });
      if (response.statusCode == 200) {
        await fetchConsentRequests(); // refresh local list
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Error updating consent status: $e');
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }
}
