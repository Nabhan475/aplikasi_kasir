import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kategori menu yang dipakai untuk mengelompokkan menu di halaman Kasir.
enum MenuCategory { makanan, minuman }

extension MenuCategoryLabel on MenuCategory {
  String get label => this == MenuCategory.makanan ? 'Makanan' : 'Minuman';

  /// Nilai yang disimpan di Firestore (field `category` pada menu).
  String get value => name;
}

/// Kata kunci untuk menebak kategori menu lama yang belum punya field
/// `category`. Menu baru/yang diedit akan menyimpan kategori secara eksplisit.
final RegExp _drinkKeywords = RegExp(
  r'\b(es|ice|teh|tea|kopi|coffee|jus|juice|susu|milk|air|minum|minuman|'
  r'soda|sirup|syrup|wedang|drink|mineral|latte|cappuccino|espresso|'
  r'milkshake|smoothie|boba)\b',
  caseSensitive: false,
);

/// Ambil kategori dari data menu Firestore.
MenuCategory menuCategoryOf(Map<String, dynamic> data) {
  final raw = (data['category'] ?? '').toString().toLowerCase();
  if (raw == MenuCategory.minuman.value) return MenuCategory.minuman;
  if (raw == MenuCategory.makanan.value) return MenuCategory.makanan;

  final name = (data['name'] ?? '').toString();
  return _drinkKeywords.hasMatch(name)
      ? MenuCategory.minuman
      : MenuCategory.makanan;
}

/// Preferensi lokal aplikasi (disimpan di perangkat dengan SharedPreferences).
///
/// - Status onboarding (hanya tampil sekali per perangkat).
/// - Kategori yang tampil paling atas di halaman Kasir, per akun pengguna.
class UserPreferences {
  UserPreferences._();

  static const String _onboardingKey = 'onboarding_seen';
  static const String _topCategoryPrefix = 'kasir_top_category_';

  static SharedPreferences? _prefs;

  /// Kategori yang tampil paling atas di Kasir untuk pengguna yang login.
  /// Halaman Kasir mendengarkan notifier ini supaya langsung ikut berubah.
  static final ValueNotifier<MenuCategory> kasirTopCategory =
      ValueNotifier<MenuCategory>(MenuCategory.makanan);

  /// Panggil sekali di `main()` sebelum `runApp`.
  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      // Bila penyimpanan lokal gagal, aplikasi tetap jalan dengan default.
      debugPrint('Gagal memuat preferensi: $e');
    }
  }

  // ---------------- Onboarding ----------------

  static bool get onboardingSeen => _prefs?.getBool(_onboardingKey) ?? false;

  static Future<void> setOnboardingSeen() async {
    await _prefs?.setBool(_onboardingKey, true);
  }

  // ---------------- Urutan kategori Kasir ----------------

  static String? _loadedUid;

  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// Muat preferensi kategori untuk akun yang sedang login.
  static void loadForCurrentUser() {
    final uid = _uid;
    if (uid == _loadedUid) return;
    _loadedUid = uid;
    final raw =
        uid == null ? null : _prefs?.getString('$_topCategoryPrefix$uid');
    kasirTopCategory.value =
        raw == MenuCategory.minuman.value
            ? MenuCategory.minuman
            : MenuCategory.makanan;
  }

  static Future<void> setKasirTopCategory(MenuCategory category) async {
    kasirTopCategory.value = category;
    final uid = _uid;
    if (uid == null) return;
    await _prefs?.setString('$_topCategoryPrefix$uid', category.value);
  }
}
