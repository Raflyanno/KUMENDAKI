import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/enums.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';

/// Panel Pengelola (F4) + Uji Kontrol Akses RBAC (N1 / U4) + SAFETY_AUDIT_LOGS
class AdminScreen extends StatefulWidget {
  final KumendakiState state;

  const AdminScreen({super.key, required this.state});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String? _selectedMountainId;
  VolcanicStatus _newStatus = VolcanicStatus.siagaBlacklist;
  WeatherCondition _newWeather = WeatherCondition.cerah;
  final TextEditingController _refController = TextEditingController(
    text: 'MAGMA Indonesia PVMBG (Pembaruan Simulasi)',
  );

  @override
  void initState() {
    super.initState();
    if (widget.state.mountains.isNotEmpty) {
      _selectedMountainId = widget.state.mountains.first.id;
    }
  }

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  Future<void> _submitUpdate() async {
    if (_selectedMountainId == null) return;
    final mountain = widget.state.getMountainById(_selectedMountainId!);

    final res = await widget.state.updateMountainStatus(
      mountain: mountain,
      newStatus: _newStatus,
      newWeather: _newWeather,
      referenceSource: _refController.text,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            res.isSuccess ? DesignColors.summit : DesignColors.hazard,
        content: Text(
          '[${res.statusCode}] ${res.message}',
          style: TextStyle(
            color: res.isSuccess ? DesignColors.canvas : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final isAdmin = widget.state.currentUser.role == UserRole.admin;

        return Scaffold(
          backgroundColor: DesignColors.canvas,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                // AppBar
                Row(
                  children: [
                    Material(
                      color: DesignColors.surface,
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
                                Border.all(color: DesignColors.borderStrong),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: DesignColors.alpine,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Panel Pengelola & Audit',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: DesignColors.alpine,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            'RBAC & SAFETY_AUDIT_LOGS (F4 / N1)',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: DesignColors.zinc400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Indikator Peran Saat Ini (U4)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: (isAdmin
                            ? DesignColors.summit
                            : DesignColors.caution)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (isAdmin
                              ? DesignColors.summit
                              : DesignColors.caution)
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isAdmin
                            ? Icons.admin_panel_settings_outlined
                            : Icons.shield_outlined,
                        size: 20,
                        color: isAdmin
                            ? DesignColors.summit
                            : DesignColors.caution,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isAdmin
                              ? 'Login sebagai Pengelola/Admin. Anda berhak memperbarui status gunung.'
                              : 'Peran saat ini: ${widget.state.currentUser.displayName}. Mencoba menyimpan akan menguji skenario U4 (HTTP 403 Forbidden).',
                          style: const TextStyle(
                            fontSize: 13,
                            color: DesignColors.alpine,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Form Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: DesignColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: DesignColors.borderStrong),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _selectedMountainId,
                        isExpanded: true,
                        dropdownColor: DesignColors.elevated,
                        style: const TextStyle(color: DesignColors.alpine),
                        decoration: InputDecoration(
                          labelText: 'Pilih Gunung',
                          labelStyle:
                              const TextStyle(color: DesignColors.zinc400),
                          filled: true,
                          fillColor: DesignColors.elevated,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                        ),
                        items: widget.state.mountains
                            .map((m) => DropdownMenuItem(
                                  value: m.id,
                                  child: Text(
                                    '${m.name} (${m.volcanicStatus.label})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedMountainId = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<VolcanicStatus>(
                        initialValue: _newStatus,
                        isExpanded: true,
                        dropdownColor: DesignColors.elevated,
                        style: const TextStyle(color: DesignColors.alpine),
                        decoration: InputDecoration(
                          labelText: 'Status Vulkanik Baru (PVMBG)',
                          labelStyle:
                              const TextStyle(color: DesignColors.zinc400),
                          filled: true,
                          fillColor: DesignColors.elevated,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                        ),
                        items: VolcanicStatus.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _newStatus = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<WeatherCondition>(
                        initialValue: _newWeather,
                        isExpanded: true,
                        dropdownColor: DesignColors.elevated,
                        style: const TextStyle(color: DesignColors.alpine),
                        decoration: InputDecoration(
                          labelText: 'Cuaca Desa Basecamp (Simulasi BMKG)',
                          labelStyle:
                              const TextStyle(color: DesignColors.zinc400),
                          filled: true,
                          fillColor: DesignColors.elevated,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                        ),
                        items: WeatherCondition.values
                            .map((w) =>
                                DropdownMenuItem(value: w, child: Text(w.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _newWeather = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _refController,
                        style: const TextStyle(color: DesignColors.alpine),
                        decoration: InputDecoration(
                          labelText: 'Sumber Rujukan Resmi (Wajib)',
                          labelStyle:
                              const TextStyle(color: DesignColors.zinc400),
                          filled: true,
                          fillColor: DesignColors.elevated,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DesignColors.borderStrong,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: DesignColors.summit,
                            foregroundColor: DesignColors.canvas,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _submitUpdate,
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: const Text(
                            'PATCH /admin/mountains/:id/status',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Audit Logs Section
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SAFETY_AUDIT_LOGS',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      'APPEND-ONLY',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: DesignColors.zinc400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (widget.state.auditLogs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: DesignColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: DesignColors.borderStrong),
                    ),
                    child: const Text(
                      'Belum ada riwayat perubahan status.',
                      style: TextStyle(color: DesignColors.zinc400),
                    ),
                  )
                else
                  ...widget.state.auditLogs.map((log) {
                    final timeStr =
                        DateFormat('dd MMM yyyy HH:mm').format(log.changedAt);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: DesignColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: DesignColors.borderStrong),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color:
                                  DesignColors.summit.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.history_edu,
                              size: 18,
                              color: DesignColors.summit,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${log.mountainName}: ${log.previousStatus.label} → ${log.newStatus.label}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: DesignColors.alpine,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Oleh: ${log.adminName} • $timeStr',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: DesignColors.zinc400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Rujukan: ${log.referenceSource}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DesignColors.zinc400,
                                  ),
                                ),
                              ],
                            ),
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
