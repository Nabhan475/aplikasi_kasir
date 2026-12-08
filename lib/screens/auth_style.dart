import 'package:flutter/material.dart';

/// Warna & gaya yang dipakai bersama oleh halaman Login dan Register.
class AuthStyle {
  AuthStyle._();

  static const Color primaryColor = Color(0xFF6952AE);
  static const Color lightColor = Color(0xFFAC94F5);
  static const Color lightField = Color(0xFFF4F4F4);

  static InputDecoration input({required String hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
      filled: true,
      fillColor: lightField,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: primaryColor, width: 1.3),
      ),
    );
  }
}

/// Validator bersama untuk form Login dan Register.
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(
    r'^[\w.+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$',
  );

  static String? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Username harus diisi';
    if (v.length < 3) return 'Username minimal 3 karakter';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email harus diisi';
    if (!_emailPattern.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  /// [minLength] 0 berarti hanya wajib diisi (dipakai di login).
  static String? password(String? value, {int minLength = 6}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Password harus diisi';
    if (minLength > 0 && v.length < minLength) {
      return 'Password minimal $minLength karakter';
    }
    return null;
  }
}
