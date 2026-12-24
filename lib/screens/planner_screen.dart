import 'package:material_ui/material_ui.dart';

import '../models/entities.dart';
import '../services/safety_gate_service.dart';
import '../state/app_state.dart';
import '../theme/design_system_theme.dart';
import 'tracking_screen.dart';

class PlannerScreen extends StatefulWidget {
  final KumendakiState state;
  final String mountainId;

  const PlannerScreen({
    super.key,
    required this.state,
    required this.mountainId,
  });

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _GearItem {
  final String category;
  final String name;
  final String detail;
  final double weightKg;
  bool packed;

  _GearItem({
    required this.category,
    required this.name,
    required this.detail,
    required this.weightKg,
    this.packed = true,
  });
}

class _PlannerScreenState extends State<PlannerScreen> {
  int _subTab = 0; // 0 = Trip Plan (Screen 03), 1 = Gear Checklist (Screen 04)

  final List<(String, String, bool)> _simaksiItems = [
    ('Online Booking Quota Reserved', '4 slots', true),
    ('National ID (KTP) Uploaded', '4 / 4', true),
    ('Trash Tally Declaration', 'Logged', true),
    ('Medical Fitness Certificate', 'Due H-1', false),
  ];

  final List<_GearItem> _gearItems = [
    _GearItem(
      category: 'Shelter & Sleep',
      name: 'Double-Layer Tent (2P)',
      detail: 'Shared • Carried by RA',
      weightKg: 2.10,
      packed: true,
    ),
    _GearItem(
      category: 'Shelter & Sleep',
      name: 'Sleeping Bag (0°C Comfort)',
      detail: 'Mandatory • Sabana windchill',
      weightKg: 0.95,
      packed: true,
    ),
    _GearItem(
      category: 'Shelter & Sleep',
      name: 'Closed-Cell Foam Pad',
      detail: 'Ground insulation',
      weightKg: 0.40,
      packed: true,
    ),
    _GearItem(
      category: 'Cold Layering & Rain',
      name: 'Waterproof Hardshell Jacket',
      detail: '10,000mm seam-sealed',
      weightKg: 0.48,
      packed: true,
    ),
    _GearItem(
      category: 'Cold Layering & Rain',
      name: 'Insulated Down Mid-Layer',
      detail: 'Summit & camp',
      weightKg: 0.42,
      packed: true,
    ),
    _GearItem(
      category: 'Cold Layering & Rain',
      name: 'Thermal Base Layer + Gloves',
      detail: 'Pending • Required for SIMAKSI check',
      weightKg: 0.45,
      packed: false,
    ),
    _GearItem(
      category: 'Hydration, Safety & Nav',
      name: '4.0 L Potable Water',
      detail: '2L bladder + 2x 1L bottles',
      weightKg: 4.00,
      packed: true,
    ),
    _GearItem(
      category: 'Hydration, Safety & Nav',
      name: 'Trail Rations & Isobutane Stove',
      detail: '2,800 kcal • Shared cookware',
      weightKg: 1.85,
      packed: true,
    ),
    _GearItem(
      category: 'Hydration, Safety & Nav',
      name: 'Headlamp 300lm + Spare Cells',
      detail: 'Mandatory for summit attack',
      weightKg: 0.45,
      packed: true,
    ),
    _GearItem(
      category: 'Hydration, Safety & Nav',
      name: 'Emergency Blanket & First Aid',
      detail: 'Pending • Hypothermia kit',
      weightKg: 0.35,
      packed: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mountain = widget.state.mountains.firstWhere(
      (m) => m.id == widget.mountainId,
      orElse: () => widget.state.mountains.first,
    );
    final gate = SafetyGateService.evaluate(
      mountain: mountain,
      allMountains: widget.state.mountains,
    );

    return Scaffold(
      backgroundColor: DesignColors.canvas,
      appBar: AppBar(
        backgroundColor: DesignColors.canvas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: DesignColors.alpine,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _subTab == 0 ? 'Trip Plan' : 'Gear Checklist',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: DesignColors.alpine,
              ),
            ),
            Text(
              '${mountain.name} • ${mountain.region}',
              style: const TextStyle(
                fontSize: 11,
                color: DesignColors.zinc400,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () => setState(() => _subTab = _subTab == 0 ? 1 : 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: DesignColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: DesignColors.borderStrong),
                ),
                child: Text(
                  _subTab == 0 ? 'Gear Checklist →' : '← Trip Plan',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: DesignColors.alpine,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _subTab == 0
          ? _buildTripPlanBody(mountain)
          : _buildGearChecklistBody(),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
          color: DesignColors.canvas,
          child: SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: DesignColors.canvas,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () {
                if (!gate.isAllowed) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: DesignColors.hazard,
                      content: Text(gate.message),
                    ),
                  );
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrackingScreen(
                      mountain: mountain,
                      state: widget.state,
                    ),
                  ),
                );
              },
              child: const Text(
                'Start Active Hike Execution  →',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripPlanBody(Mountain mountain) {
    final readyCount = _simaksiItems.where((e) => e.$3).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Hero Trip Card
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              color: DesignColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: DesignColors.borderStrong),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=1000&q=80',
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
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(999),
                              border:
                                  Border.all(color: DesignColors.borderStrong),
                            ),
                            child: const Text(
                              'Aug 14 – 16, 2026',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Text(
                            'In 12 days',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: DesignColors.summit,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mountain.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${mountain.region} • 4 Hikers • ${mountain.elevationMdpl} MASL',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: DesignColors.zinc400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Expedition Team
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DesignColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DesignColors.borderStrong),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Expedition Team',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.alpine,
                    ),
                  ),
                  Text(
                    '4 / 6 Max Group',
                    style: TextStyle(
                      fontSize: 11,
                      color: DesignColors.zinc400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  _TeamAvatar(initials: 'RA', role: 'Leader', active: true),
                  SizedBox(width: 12),
                  _TeamAvatar(initials: 'DR', role: 'Nav'),
                  SizedBox(width: 12),
                  _TeamAvatar(initials: 'FA', role: 'Medic'),
                  SizedBox(width: 12),
                  _TeamAvatar(initials: 'KP', role: 'Sweep'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // SIMAKSI Permit Prep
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
                    'SIMAKSI Permit Prep',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.alpine,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: DesignColors.summit.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$readyCount/${_simaksiItems.length} Ready',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.summit,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(_simaksiItems.length, (i) {
                final item = _simaksiItems[i];
                return InkWell(
                  onTap: () {
                    setState(() {
                      _simaksiItems[i] = (item.$1, item.$2, !item.$3);
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(
                          item.$3
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: item.$3
                              ? DesignColors.summit
                              : DesignColors.caution,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.$1,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: DesignColors.alpine,
                            ),
                          ),
                        ),
                        Text(
                          item.$2,
                          style: TextStyle(
                            fontSize: 11,
                            color: item.$3
                                ? DesignColors.zinc400
                                : DesignColors.caution,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Timed Itinerary
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DesignColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DesignColors.borderStrong),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Timed Itinerary',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.alpine,
                    ),
                  ),
                  Text(
                    'WIB (UTC+7)',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10.5,
                      color: DesignColors.zinc400,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              _ItineraryRow(
                title: 'Basecamp Check-In',
                subtitle: 'SIMAKSI verification, gear & trash inspection.',
                time: 'Day 1 • 07:30',
              ),
              _ItineraryRow(
                title: 'Ascent to Sabana Camp',
                subtitle: 'Lunch break at Pos 2, pitch tents by 14:30.',
                time: 'Day 1 • 08:30',
              ),
              _ItineraryRow(
                title: 'Summit Attack',
                subtitle: 'Headlamps required. Sunrise window at 05:38 WIB.',
                time: 'Day 2 • 03:30',
              ),
              _ItineraryRow(
                title: 'Descent & Basecamp Checkout',
                subtitle: 'Pack out waste. Estimated return by 15:00.',
                time: 'Day 2 • 10:00',
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Estimated Cost per Hiker
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DesignColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DesignColors.borderStrong),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimated Cost per Hiker',
                    style: TextStyle(fontSize: 11, color: DesignColors.zinc400),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Rp 185,000',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: DesignColors.alpine,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'SIMAKSI • Transport',
                    style: TextStyle(fontSize: 11, color: DesignColors.zinc400),
                  ),
                  Text(
                    'Shared Rations & Gas',
                    style: TextStyle(fontSize: 11, color: DesignColors.zinc400),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGearChecklistBody() {
    final packedItems = _gearItems.where((g) => g.packed).toList();
    final totalWeight =
        packedItems.fold<double>(0, (sum, item) => sum + item.weightKg);
    const limitKg = 14.0;
    final categories = _gearItems.map((e) => e.category).toSet().toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Total Pack Weight Card
        Container(
          padding: const EdgeInsets.all(16),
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
                    'Total Pack Weight',
                    style: TextStyle(fontSize: 11.5, color: DesignColors.zinc400),
                  ),
                  Text(
                    '${packedItems.length} / ${_gearItems.length} Packed',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: DesignColors.summit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    totalWeight.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: DesignColors.alpine,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    '/ 14.0 kg limit',
                    style: TextStyle(fontSize: 12, color: DesignColors.zinc400),
                  ),
                  const Spacer(),
                  Text(
                    '${(limitKg - totalWeight).toStringAsFixed(1)} kg margin left',
                    style: const TextStyle(
                      fontSize: 11,
                      color: DesignColors.zinc400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (totalWeight / limitKg).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: DesignColors.elevated,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Categorized Gear Items
        ...categories.map((cat) {
          final items = _gearItems.where((g) => g.category == cat).toList();
          final catWeight = items
              .where((g) => g.packed)
              .fold<double>(0, (s, e) => s + e.weightKg);
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      cat,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DesignColors.alpine,
                      ),
                    ),
                    Text(
                      '${catWeight.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: DesignColors.zinc400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: DesignColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DesignColors.borderStrong),
                  ),
                  child: Column(
                    children: items.map((item) {
                      return InkWell(
                        onTap: () => setState(() => item.packed = !item.packed),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.packed
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                size: 20,
                                color: item.packed
                                    ? Colors.white
                                    : DesignColors.caution,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: DesignColors.alpine,
                                      ),
                                    ),
                                    Text(
                                      item.detail,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: item.packed
                                            ? DesignColors.zinc400
                                            : DesignColors.caution,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${item.weightKg.toStringAsFixed(2)} kg',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11.5,
                                  color: DesignColors.zinc400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _TeamAvatar extends StatelessWidget {
  final String initials;
  final String role;
  final bool active;

  const _TeamAvatar({
    required this.initials,
    required this.role,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: active ? Colors.white : DesignColors.elevated,
          child: Text(
            initials,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? DesignColors.canvas : DesignColors.alpine,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          role,
          style: const TextStyle(fontSize: 10, color: DesignColors.zinc400),
        ),
      ],
    );
  }
}

class _ItineraryRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final bool isLast;

  const _ItineraryRow({
    required this.title,
    required this.subtitle,
    required this.time,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: DesignColors.summit,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: DesignColors.alpine,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: DesignColors.zinc400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10.5,
              color: DesignColors.zinc400,
            ),
          ),
        ],
      ),
    );
  }
}
