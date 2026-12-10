import 'package:material_ui/material_ui.dart';

import '../models/entities.dart';
import '../state/app_state.dart';
import '../theme/kumendaki_theme.dart';

/// Layar 11 (Figma: 11_Offline_Maps_&_Sync_Queue):
/// Peta Offline, Manajemen Paket Gunung, & Antrean Sinkronisasi Data
class OfflineSyncScreen extends StatefulWidget {
  final KumendakiState state;

  const OfflineSyncScreen({super.key, required this.state});

  @override
  State<OfflineSyncScreen> createState() => _OfflineSyncScreenState();
}

class _OfflineSyncScreenState extends State<OfflineSyncScreen> {
  final Set<String> _downloadedIds = {'prau', 'sindoro', 'slamet'};
  bool _pendingSynced = false;

  double _packageSizeMb(Mountain m) {
    // Deterministic simulated package size per mountain
    return 9.5 + (m.elevationMdpl % 11);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final mountains = widget.state.mountains;
        final downloaded =
            mountains.where((m) => _downloadedIds.contains(m.id)).toList();
        final usedMb = downloaded.fold<double>(
          0,
          (sum, m) => sum + _packageSizeMb(m),
        );
        const totalQuotaMb = 256.0;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F4EE),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                // AppBar
                Row(
                  children: [
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: const Color(0xFFDFD9CE)),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF141A18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Peta Offline & Sinkronisasi Data',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF141A18),
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Auto-Sync Status Card (#16302B)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: KumendakiColors.deepPine,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: KumendakiColors.phosphorusLime,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.cloud_sync_outlined,
                              color: Color(0xFF0B0E0D),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _pendingSynced
                                      ? '✓ Semua Data Tersinkron'
                                      : '📶 Sinyal Terdeteksi',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _pendingSynced
                                      ? 'Antrean SQLite bersih — idempotency key aktif'
                                      : 'Log GPS & stiker siap disinkronkan ke server',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFFC9D1CD),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Stiker Paspor: ${widget.state.stickers.length} / 6 Gunung',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: KumendakiColors.phosphorusLime,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _pendingSynced ? 'BERSIH' : 'SIAP SYNC',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0B0E0D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: () {
                            setState(() => _pendingSynced = true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Sinkronisasi data luring selesai dengan idempotency key.',
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: KumendakiColors.beaconOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.cloud_upload_outlined,
                              size: 18),
                          label: Text(
                            _pendingSynced
                                ? 'Sinkronkan Ulang'
                                : 'Sinkronkan Sekarang',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'SQLITE OFFLINE-FIRST • IDEMPOTENCY ANTI-DUPLIKASI',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 9.5,
                          color: Color(0xFF8A9590),
                          letterSpacing: 0.38,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Penyimpanan Offline Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDFD9CE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Penyimpanan Offline',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF141A18),
                            ),
                          ),
                          Text(
                            '${usedMb.toStringAsFixed(1)} MB / ${totalQuotaMb.toInt()} MB',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF141A18),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: (usedMb / totalQuotaMb).clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor: const Color(0xFFECE7DC),
                          color: KumendakiColors.deepPine,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${downloaded.length} paket peta topografi, jalur GPX & panduan P3K tersimpan di perangkat.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5C6662),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Paket Gunung Tersimpan Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Paket Gunung Offline',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF141A18),
                      ),
                    ),
                    Text(
                      '${downloaded.length} TERUNDUH',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5C6662),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // List of Mountain Offline Packages
                ...mountains.map((m) {
                  final isSaved = _downloadedIds.contains(m.id);
                  final sizeMb = _packageSizeMb(m).toStringAsFixed(1);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFDFD9CE)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: KumendakiColors.deepPine,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            m.stickerEmoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF141A18),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Peta Topografi + Jalur GPX + P3K',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5C6662),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isSaved
                                      ? const Color(0xFFE3ECE6)
                                      : const Color(0xFFECE7DC),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  isSaved
                                      ? '✓ $sizeMb MB • Tersimpan'
                                      : '$sizeMb MB • Belum Diunduh',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isSaved
                                        ? const Color(0xFF284B3E)
                                        : const Color(0xFF5C6662),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: isSaved ? 'Hapus cache' : 'Unduh paket',
                          icon: Icon(
                            isSaved
                                ? Icons.delete_outline_rounded
                                : Icons.download_for_offline_outlined,
                            color: isSaved
                                ? const Color(0xFF5C6662)
                                : KumendakiColors.beaconOrange,
                          ),
                          onPressed: () {
                            setState(() {
                              if (isSaved) {
                                _downloadedIds.remove(m.id);
                              } else {
                                _downloadedIds.add(m.id);
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
