import 'package:flutter/material.dart';

import '../user_preferences.dart';
import 'auth_style.dart';
import 'login_screen.dart';

/// Halaman perkenalan yang tampil sekali saat aplikasi pertama kali dibuka.
/// Setelah selesai / dilewati, status disimpan di perangkat sehingga
/// pembukaan berikutnya langsung masuk ke halaman login.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color purple = AuthStyle.primaryColor;
  static const Color softPurple = Color(0xFFEDE7FF);

  static const List<_OnboardingPage> _pages = [
    _OnboardingPage(
      icon: Icons.point_of_sale_rounded,
      title: 'Transaksi lebih cepat',
      description:
          'Pilih menu, atur jumlah, lalu selesaikan pembayaran hanya dalam '
          'beberapa ketukan.',
    ),
    _OnboardingPage(
      icon: Icons.inventory_2_outlined,
      title: 'Stok & menu terpantau',
      description:
          'Kelola menu, inventori bahan, diskon, dan jadwal shift dari satu '
          'aplikasi.',
    ),
    _OnboardingPage(
      icon: Icons.insights_rounded,
      title: 'Laporan penjualan',
      description:
          'Lihat riwayat transaksi dan ringkasan penjualan harian hingga '
          'bulanan secara real-time.',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await UserPreferences.setOnboardingSeen();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Tombol lewati
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: AnimatedOpacity(
                  opacity: _isLast ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: _isLast ? null : _finish,
                    child: const Text(
                      'Lewati',
                      style: TextStyle(
                        color: purple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Halaman perkenalan
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _PageContent(page: _pages[i]),
              ),
            ),

            // Indikator halaman
            Semantics(
              label: 'Halaman ${_index + 1} dari ${_pages.length}',
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? purple : softPurple,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
            ),

            // Tombol lanjut / mulai
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    _isLast ? 'Mulai' : 'Lanjut',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final _OnboardingPage page;

  const _PageContent({required this.page});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE7FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(page.icon, size: 76, color: AuthStyle.primaryColor),
              ),
            ),
            const SizedBox(height: 36),
            Semantics(
              header: true,
              child: Text(
                page.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF292532),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              page.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
