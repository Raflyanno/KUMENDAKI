param($Path = 'e:\Learn Coding\kumendaki_project\lib\screens\home_screen.dart')

$code = @"
import 'package:material_ui/material_ui.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/safety_gate_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import '../widgets/design_widgets.dart';
import 'admin_screen.dart';
import 'emergency_p3k_screen.dart';
import 'mountain_detail_screen.dart';
import 'offline_sync_screen.dart';
import 'passport_screen.dart';

enum _MountainFilter { semua, aman, waspada, terkunci }

class HomeScreen extends StatefulWidget {
  final KumendakiState state;
  const HomeScreen({super.key, required this.state});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  _MountainFilter _selectedFilter = _MountainFilter.semua;

  bool _matchesFilter(Mountain m) {
    switch (_selectedFilter) {
      case _MountainFilter.semua: return true;
      case _MountainFilter.aman: return m.volcanicStatus == VolcanicStatus.aman;
      case _MountainFilter.waspada: return m.volcanicStatus == VolcanicStatus.waspada;
      case _MountainFilter.terkunci: return m.volcanicStatus == VolcanicStatus.siagaBlacklist;
    }
  }

  void _showUserSwitcherSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: DesignColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: DesignColors.borderStrong),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Peran Aktif (Uji RBAC)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: DesignColors.alpine),
            ),
            const SizedBox(height: 12),
            ...SeedData.demoUsers.map((u) {
              final sel = u.id == widget.state.currentUser.id;
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                selected: sel,
                selectedTileColor: DesignColors.elevated,
                leading: CircleAvatar(
                  backgroundColor: sel ? DesignColors.caution : DesignColors.surface,
                  child: Text(u.displayName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                title: Text(u.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: DesignColors.alpine)),
                subtitle: Text(u.role.label, style: const TextStyle(color: DesignColors.zinc400)),
                trailing: sel ? const Icon(Icons.check_circle, color: DesignColors.summit) : null,
                onTap: () {
                  widget.state.switchUser(u);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
"@

Set-Content -Path $Path -Value $code -Encoding UTF8
Write-Host "Created $Path"