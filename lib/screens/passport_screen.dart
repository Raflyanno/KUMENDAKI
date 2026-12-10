import 'package:material_ui/material_ui.dart';

import '../services/anti_cheat_validator.dart';
import '../services/sync_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import 'offline_sync_screen.dart';
import 'share_card_screen.dart';

class PassportScreen extends StatelessWidget {
  final KumendakiState state;
  final ValidationResult? latestValidation;
  final SyncReport? latestSyncReport;

  const PassportScreen({
    super.key,
    required this.state,
    this.latestValidation,
    this.latestSyncReport,
  });

  String _mountainPhotoUrl(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('merbabu')) {
      return 'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=1000&q=80';
    } else if (lower.contains('slamet')) {
      return 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=1000&q=80';
    } else if (lower.contains('sindoro')) {
      return 'https://images.unsplash.com/photo-1605649487212-47bdab064df7?auto=format&fit=crop&w=1000&q=80';
    } else if (lower.contains('sumbing')) {
      return 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1000&q=80';
    } else if (lower.contains('prau')) {
      return 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1000&q=80';
    }
    return 'https://images.unsplash.com/photo-1454496522488-7a8e488e8606?auto=format&fit=crop&w=1000&q=80';
  }

  @override
  Widget build(BuildContext context) {
    final user = state.currentUser;
    final mountains = state.mountains;
    final unlockedIds = state.stickers.map((s) => s.mountainId).toSet();
    final totalMountains = mountains.isEmpty ? 1 : mountains.length;
    final unlockedCount = unlockedIds.length;
    final pct = ((unlockedCount / totalMountains) * 100).round();

    final initials = user.displayName
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: DesignColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Top Header (overflow-safe)
            Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: DesignColors.alpine,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Summit Logs & Profile',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.alpine,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OfflineSyncScreen(state: state),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.settings_outlined,
                      size: 20,
                      color: DesignColors.zinc400,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Profile Header
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: DesignColors.surface,
                child: Text(
                  initials.isEmpty ? 'RA' : initials,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: DesignColors.alpine,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      '${user.role.name.toUpperCase()} • Central Java',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: DesignColors.zinc400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3-column Stats Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              color: DesignColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DesignColors.borderStrong),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    label: 'Summits',
                    value: '$unlockedCount',
                    suffix: '/${mountains.length}',
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: DesignColors.borderStrong,
                ),
                const Expanded(
                  child: _ProfileStat(
                    label: 'Vert Gain',
                    value: '11.4k',
                    suffix: ' m',
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: DesignColors.borderStrong,
                ),
                const Expanded(
                  child: _ProfileStat(
                    label: 'Distance',
                    value: '68.2',
                    suffix: ' km',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Central Java Peak Ledger
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DesignColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DesignColors.borderStrong),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Central Java Peak Ledger',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      '$pct% Complete',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.summit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: mountains.map((m) {
                    final unlocked = unlockedIds.contains(m.id);
                    final shortName = m.name.replaceFirst('Gunung ', '');
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: unlocked ? Colors.white : DesignColors.elevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: unlocked
                              ? Colors.white
                              : DesignColors.borderStrong,
                        ),
                      ),
                      child: Text(
                        shortName,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: unlocked
                              ? DesignColors.canvas
                              : DesignColors.zinc400,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Recent Summit Logs Header
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Summit Logs',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: DesignColors.alpine,
                ),
              ),
              Text(
                'GPX Verified',
                style: TextStyle(
                  fontSize: 11,
                  color: DesignColors.zinc400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Summit Log Cards
          ...mountains.take(3).map((m) {
            final unlocked = unlockedIds.contains(m.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: unlocked
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ShareCardScreen(
                              state: state,
                              mountain: m,
                            ),
                          ),
                        );
                      }
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: DesignColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: DesignColors.borderStrong),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 120,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              _mountainPhotoUrl(m.name),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: DesignColors.elevated,
                              ),
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.25),
                                    Colors.black.withValues(alpha: 0.65),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  m.region,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? DesignColors.summit
                                          .withValues(alpha: 0.2)
                                      : DesignColors.elevated,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  unlocked ? 'Verified GPX' : 'Pending',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: unlocked
                                        ? DesignColors.summit
                                        : DesignColors.zinc400,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${m.name} • ${m.region}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: DesignColors.alpine,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${m.elevationMdpl} m',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: DesignColors.alpine,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.statusReason,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: DesignColors.zinc400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          // Offline Topo Maps
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: DesignColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DesignColors.borderStrong),
            ),
            child: const Row(
              children: [
                Icon(Icons.map_outlined, size: 20, color: DesignColors.zinc400),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Offline Topo Maps',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DesignColors.alpine,
                        ),
                      ),
                      Text(
                        'Central Java Pack • 142 MB',
                        style: TextStyle(
                          fontSize: 11,
                          color: DesignColors.zinc400,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Synced',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: DesignColors.summit,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  final String suffix;

  const _ProfileStat({
    required this.label,
    required this.value,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10.5, color: DesignColors.zinc400),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: DesignColors.alpine,
                ),
              ),
              Text(
                suffix,
                style: const TextStyle(
                  fontSize: 11,
                  color: DesignColors.zinc400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
