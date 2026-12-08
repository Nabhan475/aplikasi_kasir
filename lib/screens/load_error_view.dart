import 'package:flutter/material.dart';

/// Tampilan standar ketika data gagal dimuat, lengkap dengan tombol
/// "Coba lagi" supaya pengguna bisa memuat ulang tanpa keluar dari halaman.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.error,
    this.compact = false,
  });

  /// Pesan utama yang mudah dipahami pengguna.
  final String message;

  /// Dipanggil saat tombol "Coba lagi" ditekan.
  final VoidCallback onRetry;

  /// Detail error teknis (opsional), ditampilkan kecil di bawah pesan.
  final Object? error;

  /// true bila dipakai di dalam list/kolom (tanpa Center penuh).
  final bool compact;

  static const Color _purple = Color(0xFF6952AE);

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.cloud_off_rounded,
              size: 52,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 6),
            Text(
              '$error',
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            style: FilledButton.styleFrom(backgroundColor: _purple),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );

    if (compact) return content;
    return Center(child: SingleChildScrollView(child: content));
  }
}
