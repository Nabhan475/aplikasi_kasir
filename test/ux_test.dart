import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kasir_bubur_ayam_72/screens/auth_style.dart';
import 'package:kasir_bubur_ayam_72/screens/load_error_view.dart';
import 'package:kasir_bubur_ayam_72/screens/onboarding_screen.dart';
import 'package:kasir_bubur_ayam_72/user_preferences.dart';

void main() {
  group('AuthValidators', () {
    test('email', () {
      expect(AuthValidators.email(''), 'Email harus diisi');
      expect(AuthValidators.email('abc'), 'Format email tidak valid');
      expect(AuthValidators.email('a@b'), 'Format email tidak valid');
      expect(AuthValidators.email('kasir@toko.co.id'), isNull);
    });

    test('password', () {
      expect(AuthValidators.password(''), 'Password harus diisi');
      expect(AuthValidators.password('123'), 'Password minimal 6 karakter');
      expect(AuthValidators.password('123', minLength: 0), isNull);
      expect(AuthValidators.password('123456'), isNull);
    });

    test('username', () {
      expect(AuthValidators.username(' '), 'Username harus diisi');
      expect(AuthValidators.username('ab'), 'Username minimal 3 karakter');
      expect(AuthValidators.username('budi'), isNull);
    });
  });

  group('menuCategoryOf', () {
    test('memakai field category bila ada', () {
      expect(
        menuCategoryOf({'name': 'Es Teh', 'category': 'makanan'}),
        MenuCategory.makanan,
      );
      expect(
        menuCategoryOf({'name': 'Bubur', 'category': 'minuman'}),
        MenuCategory.minuman,
      );
    });

    test('menebak dari nama untuk menu lama', () {
      expect(menuCategoryOf({'name': 'Es Jeruk'}), MenuCategory.minuman);
      expect(menuCategoryOf({'name': 'Teh Manis'}), MenuCategory.minuman);
      expect(
        menuCategoryOf({'name': 'Bubur Ayam Spesial'}),
        MenuCategory.makanan,
      );
      expect(menuCategoryOf({'name': 'Sate Telur'}), MenuCategory.makanan);
    });
  });

  testWidgets('LoadErrorView memanggil onRetry', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoadErrorView(
            message: 'Gagal memuat menu.',
            onRetry: () => retried++,
          ),
        ),
      ),
    );
    expect(find.text('Gagal memuat menu.'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    expect(retried, 1);
  });

  testWidgets('Onboarding: geser halaman sampai tombol Mulai', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await UserPreferences.init();
    expect(UserPreferences.onboardingSeen, isFalse);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('Transaksi lebih cepat'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Stok & menu terpantau'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan penjualan'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
  });
}
