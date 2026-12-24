import 'package:material_ui/material_ui.dart';

import '../data/seed_data.dart';
import '../models/entities.dart';
import '../models/enums.dart';
import '../services/backend_config.dart';
import '../services/safety_gate_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import 'admin_screen.dart';
import 'mountain_detail_screen.dart';
import 'passport_screen.dart';
import 'planner_screen.dart';
import 'tracking_screen.dart';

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
  int _navIndex = 0;
  bool _showSearch = false;

  bool _matchesFilter(Mountain m) {
    switch (_selectedFilter) {
      case _MountainFilter.semua:
        return true;
      case _MountainFilter.aman:
        return m.volcanicStatus == VolcanicStatus.aman;
      case _MountainFilter.waspada:
        return m.volcanicStatus == VolcanicStatus.waspada;
      case _MountainFilter.terkunci:
        return m.volcanicStatus == VolcanicStatus.siagaBlacklist;
    }
  }

  /// Mapping foto asli gunung-gunung di Jawa Tengah berdasarkan nama gunung
  String _mountainPhotoUrl(Mountain m) {
    final name = m.name.toLowerCase();
    if (name.contains('merbabu')) {
      return 'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('slamet')) {
      return 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('sindoro')) {
      return 'https://images.unsplash.com/photo-1605649487212-47bdab064df7?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('sumbing')) {
      return 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('prau')) {
      return 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('lawu')) {
      return 'https://images.unsplash.com/photo-1454496522488-7a8e488e8606?auto=format&fit=crop&w=1000&q=80';
    } else if (name.contains('merapi')) {
      return 'https://images.unsplash.com/photo-1542224566-6e85f2e6772f?auto=format&fit=crop&w=1000&q=80';
    }
    return 'https://images.unsplash.com/photo-1486870591958-9b9d0d1dda99?auto=format&fit=crop&w=1000&q=80';
  }

  void _showUserSwitcherSheet(BuildContext context) {
    if (BackendConfig.isSupabaseConfigured) {
      _showSupabaseAuthSheet(context);
      return;
    }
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: DesignColors.alpine,
              ),
            ),
            const SizedBox(height: 12),
            ...SeedData.demoUsers.map((u) {
              final sel = u.id == widget.state.currentUser.id;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                selected: sel,
                selectedTileColor: DesignColors.elevated,
                leading: CircleAvatar(
                  backgroundColor:
                      sel ? DesignColors.caution : DesignColors.surface,
                  child: Text(
                    u.displayName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  u.displayName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: DesignColors.alpine,
                  ),
                ),
                subtitle: Text(
                  u.role.label,
                  style: const TextStyle(color: DesignColors.zinc400),
                ),
                trailing: sel
                    ? const Icon(Icons.check_circle, color: DesignColors.summit)
                    : null,
                onTap: () async {
                  await widget.state.switchUser(u);
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showSupabaseAuthSheet(BuildContext context) {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    bool isRegister = false;
    bool busy = false;
    String? feedback;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DesignColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: DesignColors.borderStrong),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final signedIn = widget.state.authService.hasActiveSession;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  signedIn
                      ? 'Akun KUMENDAKI (${widget.state.currentUser.role.label})'
                      : (isRegister ? 'Daftar Akun Pendaki' : 'Masuk Akun KUMENDAKI'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: DesignColors.alpine,
                  ),
                ),
                const SizedBox(height: 8),
                if (signedIn) ...[
                  Text(
                    '${widget.state.currentUser.displayName} • ${widget.state.currentUser.email}',
                    style: const TextStyle(color: DesignColors.zinc400),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: DesignColors.hazard,
                      ),
                      onPressed: busy
                          ? null
                          : () async {
                              setSheetState(() => busy = true);
                              await widget.state.signOutSupabase();
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                            },
                      child: const Text('Keluar (Sign Out)'),
                    ),
                  ),
                ] else ...[
                  if (isRegister) ...[
                    TextField(
                      controller: nameCtrl,
                      style: const TextStyle(color: DesignColors.alpine),
                      decoration: const InputDecoration(
                        labelText: 'Nama Tampilan',
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: DesignColors.alpine),
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    style: const TextStyle(color: DesignColors.alpine),
                    decoration: const InputDecoration(labelText: 'Kata Sandi'),
                  ),
                  if (feedback != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      feedback!,
                      style: const TextStyle(
                        color: DesignColors.caution,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () async {
                              setSheetState(() {
                                busy = true;
                                feedback = null;
                              });
                              final res = isRegister
                                  ? await widget.state.signUpWithSupabase(
                                      email: emailCtrl.text,
                                      password: passCtrl.text,
                                      displayName: nameCtrl.text,
                                    )
                                  : await widget.state.signInWithSupabase(
                                      email: emailCtrl.text,
                                      password: passCtrl.text,
                                    );
                              if (!sheetCtx.mounted) return;
                              if (res.success && res.user != null) {
                                Navigator.pop(sheetCtx);
                              } else {
                                setSheetState(() {
                                  busy = false;
                                  feedback = res.message;
                                });
                              }
                            },
                      child: Text(isRegister ? 'Daftar' : 'Masuk'),
                    ),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => setSheetState(() => isRegister = !isRegister),
                    child: Text(
                      isRegister
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar Pendaki',
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final allMountains = widget.state.mountains;
        final filteredMountains = allMountains.where((m) {
          final matchesQuery = _searchQuery.trim().isEmpty ||
              m.name.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchesQuery && _matchesFilter(m);
        }).toList();

        return Scaffold(
      backgroundColor: const Color(0xFF0B0E11),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                // Top Header (Region / Role Switcher & Offline Sync / Admin)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () => _showUserSwitcherSheet(context),
                              borderRadius: BorderRadius.circular(12),
                              child: const Row(
                                children: [
                                  Text(
                                    'Central Java',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: DesignColors.alpine,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: DesignColors.alpine,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _GlassIconButton(
                                  icon: widget.state.isRefreshingRemote
                                      ? Icons.hourglass_top_rounded
                                      : Icons.cloud_sync_outlined,
                                  onTap: widget.state.isRefreshingRemote
                                      ? () {}
                                      : () async {
                                          final res = await widget.state
                                              .refreshRemoteData();
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(res.message),
                                            ),
                                          );
                                        },
                                ),
                                const SizedBox(width: 8),
                                _GlassIconButton(
                                  icon: _showSearch
                                      ? Icons.close_rounded
                                      : Icons.tune_rounded,
                                  onTap: () => setState(
                                    () => _showSearch = !_showSearch,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _GlassIconButton(
                                  icon: Icons.admin_panel_settings_outlined,
                                  onTap: () => _openScreen(
                                    AdminScreen(state: widget.state),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (_showSearch) ...[
                          const SizedBox(height: 14),
                          TextField(
                            onChanged: (val) =>
                                setState(() => _searchQuery = val),
                            style: const TextStyle(color: DesignColors.alpine),
                            decoration: InputDecoration(
                              hintText: 'Search Central Java peaks...',
                              hintStyle: const TextStyle(
                                color: DesignColors.zinc400,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: DesignColors.zinc400,
                              ),
                              filled: true,
                              fillColor: DesignColors.surface,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: DesignColors.borderStrong,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: DesignColors.borderStrong,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _MountainFilter.values.map((filter) {
                                final selected = _selectedFilter == filter;
                                final label = switch (filter) {
                                  _MountainFilter.semua => 'All Peaks',
                                  _MountainFilter.aman => 'Normal (Aman)',
                                  _MountainFilter.waspada =>
                                    'Advisory (Waspada)',
                                  _MountainFilter.terkunci => 'Restricted',
                                };
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(label),
                                    selected: selected,
                                    onSelected: (_) =>
                                        setState(() => _selectedFilter = filter),
                                    backgroundColor: DesignColors.surface,
                                    selectedColor: DesignColors.elevated,
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? DesignColors.alpine
                                          : DesignColors.zinc400,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                    side: BorderSide(
                                      color: selected
                                          ? DesignColors.alpine
                                              .withValues(alpha: 0.4)
                                          : DesignColors.borderStrong,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Mountain Cards List (Panora Style)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  sliver: SliverList.separated(
                    itemCount: filteredMountains.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final mountain = filteredMountains[index];
                      final gate = SafetyGateService.evaluate(
                        mountain: mountain,
                        allMountains: allMountains,
                      );
                      final isLocked = !gate.isAllowed;

                      return GestureDetector(
                        onTap: () => _openScreen(
                          MountainDetailScreen(
                            mountain: mountain,
                            state: widget.state,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: Container(
                            height: 230,
                            decoration: BoxDecoration(
                              color: DesignColors.surface,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  _mountainPhotoUrl(mountain),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          DesignColors.elevated,
                                          DesignColors.surface,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.15),
                                        Colors.black.withValues(alpha: 0.20),
                                        Colors.black.withValues(alpha: 0.78),
                                      ],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Top Pills
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.18),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isLocked
                                                  ? const Color(0xFFEF4444)
                                                  : mountain.volcanicStatus ==
                                                          VolcanicStatus.waspada
                                                      ? const Color(0xFFF59E0B)
                                                      : const Color(0xFF22C55E),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${mountain.elevationMdpl} MASL • ${isLocked ? "LOCKED" : mountain.volcanicStatus.name.toUpperCase()}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.16),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.18),
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.more_horiz_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                // Oversized Bottom Title
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.95),
                                      Colors.white.withValues(alpha: 0.58),
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    mountain.name.replaceFirst('Gunung ', ''),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 44,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      letterSpacing: -1.5,
                                      color: Colors.white,
                                    ),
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
                    },
                  ),
                ),
              ],
            ),
          ),

          // Floating Glass Bottom Navigation Capsule
          Positioned(
            left: 36,
            right: 36,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF12161B).withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavCapsuleItem(
                    icon: Icons.explore_rounded,
                    label: 'Jelajah',
                    active: _navIndex == 0,
                    onTap: () => setState(() => _navIndex = 0),
                  ),
                  _NavCapsuleItem(
                    icon: Icons.calendar_today_outlined,
                    label: 'Rencana',
                    active: _navIndex == 1,
                    onTap: () {
                      setState(() => _navIndex = 1);
                      final target = filteredMountains.isNotEmpty
                          ? filteredMountains.first
                          : allMountains.first;
                      _openScreen(
                        PlannerScreen(mountainId: target.id, state: widget.state),
                      );
                    },
                  ),
                  _NavCapsuleItem(
                    icon: Icons.near_me_outlined,
                    label: 'Aktif',
                    active: _navIndex == 2,
                    onTap: () {
                      setState(() => _navIndex = 2);
                      final target = filteredMountains.isNotEmpty
                          ? filteredMountains.first
                          : allMountains.first;
                      _openScreen(
                        TrackingScreen(mountain: target, state: widget.state),
                      );
                    },
                  ),
                  _NavCapsuleItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Profil',
                    active: _navIndex == 3,
                    onTap: () {
                      setState(() => _navIndex = 3);
                      _openScreen(PassportScreen(state: widget.state));
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: DesignColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: DesignColors.borderStrong),
        ),
        child: Icon(icon, color: DesignColors.alpine, size: 19),
      ),
    );
  }
}

class _NavCapsuleItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavCapsuleItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: active ? Colors.white : DesignColors.zinc400,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? Colors.white : DesignColors.zinc400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}