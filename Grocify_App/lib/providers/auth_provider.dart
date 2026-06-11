// lib/providers/auth_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String?    _token;
  bool       _loading = false;
  String?    _error;

  UserModel? get user    => _user;
  String?    get token   => _token;
  bool       get loading => _loading;
  String?    get error   => _error;
  bool       get isLoggedIn => _token != null && _user != null;

  void _setLoading(bool v) { _loading = v; notifyListeners(); }
  void _setError(String? v){ _error = v; notifyListeners(); }

  // ── Load from storage ─────────────────────────────────────────────────────
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.keyToken);
    final ud   = prefs.getString(AppConstants.keyUser);
    if (ud != null) _user = UserModel.fromJson(json.decode(ud));
    notifyListeners();
  }

  Future<void> _saveSession(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyToken, token);
    await prefs.setString(AppConstants.keyUser,  json.encode(user.toJson()));
    _token = token;
    _user  = user;
  }

  // ── Register ──────────────────────────────────────────────────────────────
  Future<bool> register(String name, String email, String password, String? phone) async {
    _setLoading(true); _setError(null);
    try {
      final res = await ApiService.post('/auth/register', {
        'name': name, 'email': email, 'password': password, 'phone': phone,
      });
      if (res['success'] == true) {
        await _saveSession(res['token'], UserModel.fromJson(res['user']));
        notifyListeners(); return true;
      }
      _setError(res['message']); return false;
    } catch (e) {
      _setError('Network error. Please try again.'); return false;
    } finally { _setLoading(false); }
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _setLoading(true); _setError(null);
    try {
      final res = await ApiService.post('/auth/login', {
        'email': email, 'password': password,
      });
      if (res['success'] == true) {
        await _saveSession(res['token'], UserModel.fromJson(res['user']));
        notifyListeners(); return true;
      }
      _setError(res['message']); return false;
    } catch (e) {
      _setError('Network error. Please try again.'); return false;
    } finally { _setLoading(false); }
  }

  // ── Forgot password ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    _setLoading(true); _setError(null);
    try {
      final res = await ApiService.post('/auth/forgot-password', {'email': email});
      return res;
    } catch (e) {
      return {'success': false, 'message': 'Network error.'};
    } finally { _setLoading(false); }
  }

  // ── Reset password ────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    _setLoading(true); _setError(null);
    try {
      final res = await ApiService.post('/auth/reset-password',
          {'token': token, 'newPassword': newPassword});
      return res;
    } catch (e) {
      return {'success': false, 'message': 'Network error.'};
    } finally { _setLoading(false); }
  }

  // ── Update profile ────────────────────────────────────────────────────────
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _setLoading(true); _setError(null);
    try {
      final res = await ApiService.put('/auth/profile', data, auth: true);
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyUser, json.encode(_user!.toJson()));
        notifyListeners(); return true;
      }
      _setError(res['message']); return false;
    } catch (e) {
      _setError('Network error.'); return false;
    } finally { _setLoading(false); }
  }

  // ── Change password ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> changePassword(String current, String newPass) async {
    _setLoading(true);
    try {
      final res = await ApiService.put('/auth/change-password',
          {'currentPassword': current, 'newPassword': newPass}, auth: true);
      return res;
    } catch (e) {
      return {'success': false, 'message': 'Network error.'};
    } finally { _setLoading(false); }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUser);
    _token = null; _user = null;
    notifyListeners();
  }
}
