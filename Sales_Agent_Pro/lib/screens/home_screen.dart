import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<AppProvider>();
      await p.refreshLocation();
      // Auto-fetch nearby shops on startup
      if (p.showNearbyShops && p.currentPosition != null) {
        p.fetchNearbyShops();
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: [
        _dashboard(p), _customers(p), _orders(p), _beatPlan(p), _more(p),
      ])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i),
        height: 62, labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined, size: 20), selectedIcon: Icon(Icons.dashboard, size: 20), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.store_outlined, size: 20), selectedIcon: Icon(Icons.store, size: 20), label: 'Customers'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined, size: 20), selectedIcon: Icon(Icons.receipt_long, size: 20), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.route_outlined, size: 20), selectedIcon: Icon(Icons.route, size: 20), label: 'Beat Plan'),
          NavigationDestination(icon: Icon(Icons.more_horiz, size: 20), selectedIcon: Icon(Icons.more_horiz, size: 20), label: 'More'),
        ],
      ),
    );
  }

  // =========== DASHBOARD ===========
  Widget _dashboard(AppProvider p) {
    final rep = p.currentRep;
    final visit = p.activeVisit;
    final visits = p.todayVisits;
    final todayRetailers = p.retailers.where((r) => r.beat == AppConfig.todayBeat).toList();
    final fmt = NumberFormat.compact();

    return CustomScrollView(slivers: [
      // Header with gradient
      SliverToBoxAdapter(child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: const BoxDecoration(gradient: AppTheme.headerGradient,
          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Greeting row
          Row(children: [
            CircleAvatar(radius: 20, backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(rep?.name[0].toUpperCase() ?? 'S', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hello, ${rep?.name.split(' ').first ?? 'Agent'}', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              Text('${rep?.designation ?? ''} \u2022 ${rep?.region ?? ''}', style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 11)),
            ])),
            Column(children: [
              Icon(Icons.calendar_today, color: Colors.white.withOpacity(0.6), size: 14),
              const SizedBox(height: 2),
              Text(DateFormat('dd MMM').format(DateTime.now()), style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.w600)),
            ]),
          ]),
          const SizedBox(height: 14),

          // Target progress
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Row(children: [
                const Text('Monthly Target', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
                const Spacer(),
                Text('${rep?.targetPercent.toStringAsFixed(0) ?? 0}%', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (rep?.targetPercent ?? 0) / 100,
                  minHeight: 6,
                  backgroundColor: Colors.white.withOpacity(0.15),
                  color: (rep?.targetPercent ?? 0) >= 80 ? const Color(0xFF4ADE80) : (rep?.targetPercent ?? 0) >= 50 ? AppTheme.warning : AppTheme.error,
                )),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Achieved: \u20B9${fmt.format(rep?.achievedMonthly ?? 0)}', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
                Text('Target: \u20B9${fmt.format(rep?.targetMonthly ?? 0)}', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),

          // KPI row
          Row(children: [
            _kpi('${visits.length}', 'Visits\nToday', Icons.location_on),
            _kpi('${visits.where((v) => v.orderIntent).length}', 'Orders\nToday', Icons.shopping_cart),
            _kpi('${todayRetailers.length - visits.length}', 'Pending\nCalls', Icons.pending_actions),
            _kpi('${visits.fold<int>(0, (s, v) => s + v.durationMinutes)}m', 'Field\nTime', Icons.timer),
          ]),
        ]),
      )),

      // Active visit banner
      if (visit != null) SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        child: _activeVisitCard(p, visit),
      )),

      // Today's beat plan
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Row(children: [
          Text("Today's Beat (${AppConfig.todayBeat})", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const Spacer(),
          Text('${todayRetailers.length} shops', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ]),
      )),

      if (todayRetailers.isEmpty)
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12)),
            child: const Column(children: [
              Icon(Icons.event_busy, size: 32, color: AppTheme.textSecondary),
              SizedBox(height: 6),
              Text('No shops scheduled today', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ]),
          ),
        ))
      else
        SliverList(delegate: SliverChildBuilderDelegate((_, i) {
          final r = todayRetailers[i];
          final visited = visits.any((v) => v.retailerId == r.id);
          final dist = p.getDistanceToRetailer(r);
          final inRange = p.isWithinGeofence(r);
          return Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            child: _shopTile(r, visited, dist, inRange, p.hasActiveVisit),
          );
        }, childCount: todayRetailers.length)),

      // Quick actions
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: const Text('Quick Actions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      )),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        sliver: SliverGrid.count(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.9,
          children: [
            _quickAction(Icons.add_shopping_cart, 'New\nOrder', AppTheme.success, () => setState(() => _tab = 2)),
            _quickAction(Icons.currency_rupee, 'Collect\nPayment', AppTheme.warning, () {}),
            _quickAction(Icons.bar_chart, 'Reports', AppTheme.primary, () {}),
            _quickAction(Icons.receipt, 'Expenses', AppTheme.accent, () {}),
          ],
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 10)),
    ]);
  }

  Widget _kpi(String val, String label, IconData icon) => Expanded(child: Container(
    margin: const EdgeInsets.symmetric(horizontal: 3),
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Icon(icon, color: Colors.white, size: 16),
      const SizedBox(height: 4),
      Text(val, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, height: 1.2), textAlign: TextAlign.center),
    ]),
  ));

  Widget _activeVisitCard(AppProvider p, visit) {
    final d = visit.durationDuration;
    final mm = d.inMinutes.toString().padLeft(2, '0');
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(gradient: AppTheme.successGradient, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppTheme.success.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.storefront, color: Colors.white, size: 22)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Active Visit', style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          Text(visit.retailerName, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          Row(children: [
            if (p.isAutoRecording) ...[
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
              const SizedBox(width: 3), const Text('REC', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
            ],
            Text('$mm:$ss', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'monospace')),
          ]),
        ])),
        Column(children: [
          _miniActionBtn(Icons.note_add, () => Navigator.pushNamed(context, '/recorder')),
          const SizedBox(height: 4),
          _miniActionBtn(Icons.logout, () => Navigator.pushNamed(context, '/checkout')),
        ]),
      ]),
    );
  }

  Widget _miniActionBtn(IconData icon, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8),
    child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: Colors.white, size: 16)));

  Widget _shopTile(retailer, bool visited, double? dist, bool inRange, bool hasActive) {
    final distTxt = dist != null ? (dist < 1000 ? '${dist.round()}m' : '${(dist / 1000).toStringAsFixed(1)}km') : '';
    return InkWell(
      onTap: visited || hasActive ? null : () { context.read<AppProvider>().selectRetailer(retailer); Navigator.pushNamed(context, '/checkin'); },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: visited ? AppTheme.success.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: visited ? AppTheme.success.withOpacity(0.3) : inRange ? AppTheme.primary.withOpacity(0.3) : AppTheme.divider),
        ),
        child: Row(children: [
          // Status indicator
          Container(width: 4, height: 36, decoration: BoxDecoration(
            color: visited ? AppTheme.success : inRange ? AppTheme.primary : AppTheme.divider,
            borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(retailer.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12,
                color: visited ? AppTheme.success : AppTheme.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (visited) const Icon(Icons.check_circle, color: AppTheme.success, size: 14)
              else if (retailer.hasOutstanding) Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.08), borderRadius: BorderRadius.circular(4)),
                child: Text('\u20B9${retailer.outstanding.toInt()}', style: const TextStyle(fontSize: 8, color: AppTheme.error, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              Text(retailer.address, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (distTxt.isNotEmpty) ...[
                const Text(' \u2022 ', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                Icon(Icons.place, size: 10, color: inRange ? AppTheme.success : AppTheme.textSecondary),
                Text(distTxt, style: TextStyle(fontSize: 10, color: inRange ? AppTheme.success : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
              ],
            ]),
          ])),
        ]),
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, Color c, VoidCallback onTap) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(12),
    child: Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.divider)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: c, size: 18)),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.textPrimary, height: 1.2), textAlign: TextAlign.center),
      ]),
    ),
  );

  // =========== CUSTOMERS ===========
  Widget _customers(AppProvider p) {
    final search = ValueNotifier('');
    return StatefulBuilder(builder: (ctx, setLocal) {
      final allRetailers = p.retailers;
      final query = search.value.toLowerCase();
      final filtered = query.isEmpty ? allRetailers : allRetailers.where((r) => r.name.toLowerCase().contains(query) || r.address.toLowerCase().contains(query) || r.contactPerson.toLowerCase().contains(query) || (r.isNearbyShop && r.osmShopType.toLowerCase().contains(query))).toList();

      // Sort: nearby shops by distance (closest first)
      if (p.currentPosition != null) {
        filtered.sort((a, b) {
          final da = p.getDistanceToRetailer(a) ?? double.infinity;
          final db = p.getDistanceToRetailer(b) ?? double.infinity;
          return da.compareTo(db);
        });
      }

      return Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Customers', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${filtered.length} shops', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            ]),
            const SizedBox(height: 8),
            // Nearby shops toggle + refresh
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: p.showNearbyShops ? AppTheme.success.withOpacity(0.06) : AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.showNearbyShops ? AppTheme.success.withOpacity(0.3) : AppTheme.divider),
              ),
              child: Row(children: [
                Icon(Icons.location_searching, size: 16, color: p.showNearbyShops ? AppTheme.success : AppTheme.textSecondary),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Nearby Shops (Live GPS)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  Text(p.isLoadingNearby ? 'Searching nearby...'
                      : p.showNearbyShops ? '${p.nearbyShops.length} real shops found within ${AppConfig.nearbySearchRadiusMeters}m'
                      : 'Show only demo retailers',
                    style: TextStyle(fontSize: 10, color: p.nearbyError != null ? AppTheme.error : AppTheme.textSecondary)),
                ])),
                if (p.isLoadingNearby)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else ...[
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 18),
                    onPressed: () async {
                      await p.refreshLocation();
                      p.fetchNearbyShops();
                    },
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    color: AppTheme.primary,
                    tooltip: 'Refresh nearby shops',
                  ),
                  SizedBox(width: 32, height: 24, child: FittedBox(child: Switch(
                    value: p.showNearbyShops,
                    onChanged: (v) { p.toggleNearbyShops(v); setLocal(() {}); },
                    activeColor: AppTheme.success,
                  ))),
                ],
              ]),
            ),
            const SizedBox(height: 8),
            TextField(
              onChanged: (v) { search.value = v; setLocal(() {}); },
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search by name, area, shop type...',
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true, fillColor: AppTheme.surface, isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ]),
        ),
        // List
        Expanded(child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: filtered.length,
          itemBuilder: (_, i) {
            final r = filtered[i];
            final dist = p.getDistanceToRetailer(r);
            final inRange = p.isWithinGeofence(r);
            final distTxt = dist != null ? (dist < 1000 ? '${dist.round()}m' : '${(dist / 1000).toStringAsFixed(1)}km') : '';
            return Padding(padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: p.hasActiveVisit ? null : () { p.selectRetailer(r); Navigator.pushNamed(context, '/checkin'); },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: r.isNearbyShop ? const Color(0xFFF0F9FF) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: r.isNearbyShop ? const Color(0xFF0EA5E9).withOpacity(0.3) : AppTheme.divider),
                  ),
                  child: Row(children: [
                    Container(width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: r.isNearbyShop ? const Color(0xFF0EA5E9).withOpacity(0.1) : _typeColor(r.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        r.isNearbyShop ? Icons.near_me : _typeIcon(r.type),
                        color: r.isNearbyShop ? const Color(0xFF0EA5E9) : _typeColor(r.type), size: 20,
                      )),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text(r.isNearbyShop
                          ? r.address
                          : '${r.contactPerson} \u2022 ${r.address}',
                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Row(children: [
                        if (r.isNearbyShop) ...[
                          _miniTag('NEARBY', const Color(0xFF0EA5E9)),
                          const SizedBox(width: 4),
                          if (r.osmShopType.isNotEmpty) _miniTag(r.osmShopType.toUpperCase(), const Color(0xFF8B5CF6)),
                        ] else ...[
                          _miniTag(r.type.toUpperCase(), _typeColor(r.type)),
                          const SizedBox(width: 4),
                          if (r.beat.isNotEmpty) _miniTag(r.beat, AppTheme.primary),
                          if (r.hasOutstanding) ...[const SizedBox(width: 4), _miniTag('\u20B9${r.outstanding.toInt()} due', AppTheme.error)],
                        ],
                      ]),
                    ])),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      if (distTxt.isNotEmpty) Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: inRange ? AppTheme.success.withOpacity(0.1) : AppTheme.surface, borderRadius: BorderRadius.circular(6)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(inRange ? Icons.check_circle : Icons.place, size: 10, color: inRange ? AppTheme.success : AppTheme.textSecondary),
                          const SizedBox(width: 2),
                          Text(distTxt, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: inRange ? AppTheme.success : AppTheme.textSecondary)),
                        ])),
                      if (!r.isNearbyShop && r.lastOrderValue > 0) Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Last: \u20B9${r.lastOrderValue.toInt()}', style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
                      ),
                    ]),
                  ]),
                ),
              ),
            );
          },
        )),
      ]);
    });
  }

  // =========== ORDERS ===========
  Widget _orders(AppProvider p) {
    final products = AppConfig.productCatalog;
    final categories = products.map((p) => p['category'] as String).toSet().toList();

    return StatefulBuilder(builder: (ctx, setLocal) {
      return DefaultTabController(
        length: categories.length + 1,
        child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(children: [
              const Text('Product Catalog', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${products.length} items', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            ])),
          const SizedBox(height: 8),
          SizedBox(height: 32,
            child: TabBar(
              isScrollable: true, tabAlignment: TabAlignment.start,
              labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              tabs: [const Tab(text: 'All'), ...categories.map((c) => Tab(text: c))],
            ),
          ),
          Expanded(child: TabBarView(children: [
            _productList(products),
            ...categories.map((c) => _productList(products.where((p) => p['category'] == c).toList())),
          ])),
        ]),
      );
    });
  }

  Widget _productList(List<Map<String, dynamic>> prods) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: prods.length,
      itemBuilder: (_, i) {
        final p = prods[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.divider)),
          child: Row(children: [
            Container(width: 42, height: 42,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.inventory_2, color: AppTheme.primary, size: 20)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p['name'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              Row(children: [
                _miniTag(p['category'], AppTheme.primary),
                const SizedBox(width: 4),
                Text('MRP: \u20B9${p['mrp']}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
              ]),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('\u20B9${p['ptr']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.success)),
              const Text('PTR/pc', style: TextStyle(fontSize: 8, color: AppTheme.textSecondary)),
            ]),
          ]),
        );
      },
    );
  }

  // =========== BEAT PLAN ===========
  Widget _beatPlan(AppProvider p) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: const Text('Beat Plan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
      const SizedBox(height: 8),
      // Day selector
      SizedBox(height: 48, child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: AppConfig.beatDays.length,
        itemBuilder: (_, i) {
          final day = AppConfig.beatDays[i];
          final isToday = day == AppConfig.todayBeat;
          final count = p.retailers.where((r) => r.beat == day).length;
          return Padding(padding: const EdgeInsets.only(right: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isToday ? AppTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isToday ? AppTheme.primary : AppTheme.divider),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(day.substring(0, 3), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isToday ? Colors.white : AppTheme.textPrimary)),
                Text('$count', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isToday ? Colors.white : AppTheme.primary)),
              ]),
            ),
          );
        },
      )),
      const SizedBox(height: 10),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text("Today: ${AppConfig.todayBeat} (${p.retailers.where((r) => r.beat == AppConfig.todayBeat).length} shops)",
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
      const SizedBox(height: 6),
      Expanded(child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: p.retailers.where((r) => r.beat == AppConfig.todayBeat).length,
        itemBuilder: (_, i) {
          final r = p.retailers.where((r) => r.beat == AppConfig.todayBeat).toList()[i];
          final visited = p.todayVisits.any((v) => v.retailerId == r.id);
          return Padding(padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: visited ? AppTheme.success.withOpacity(0.04) : Colors.white,
                borderRadius: BorderRadius.circular(12), border: Border.all(color: visited ? AppTheme.success.withOpacity(0.3) : AppTheme.divider)),
              child: Row(children: [
                CircleAvatar(radius: 14, backgroundColor: visited ? AppTheme.success : AppTheme.primary.withOpacity(0.1),
                  child: visited ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : Text('${i + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: visited ? AppTheme.success : AppTheme.textPrimary)),
                  Text('${r.contactPerson} \u2022 ${r.address}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                ])),
                if (!visited && !p.hasActiveVisit) IconButton(
                  icon: const Icon(Icons.login, color: AppTheme.primary, size: 18),
                  onPressed: () { p.selectRetailer(r); Navigator.pushNamed(context, '/checkin'); },
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
              ]),
            ),
          );
        },
      )),
    ]);
  }

  // =========== MORE ===========
  Widget _more(AppProvider p) {
    final rep = p.currentRep;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('More', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        // Profile card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
          child: Row(children: [
            CircleAvatar(radius: 24, backgroundColor: AppTheme.primary,
              child: Text(rep?.name[0].toUpperCase() ?? 'S', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(rep?.name ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text('${rep?.designation ?? ''} \u2022 ${rep?.id ?? ''}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              Text('${rep?.email ?? ''} \u2022 ${rep?.phone ?? ''}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
        // Menu items
        _moreItem(Icons.person_outline, 'My Profile', 'View & edit profile'),
        _moreItem(Icons.history, 'Visit History', '${p.todayVisits.length} visits today'),
        _moreItem(Icons.receipt_long, 'My Orders', 'Order history'),
        _moreItem(Icons.currency_rupee, 'Collections', 'Payment tracking'),
        _moreItem(Icons.receipt, 'Expenses', 'Travel & daily expenses'),
        _moreItem(Icons.bar_chart, 'Reports', 'Performance analytics'),
        _moreItem(Icons.settings_outlined, 'Settings', 'App preferences'),
        _moreItem(Icons.help_outline, 'Help & Support', 'Contact admin'),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 42, child: OutlinedButton.icon(
          onPressed: () async { await p.logout(); if (context.mounted) Navigator.pushReplacementNamed(context, '/login'); },
          icon: const Icon(Icons.logout, color: AppTheme.error, size: 18),
          label: const Text('Sign Out', style: TextStyle(color: AppTheme.error, fontSize: 13)),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        )),
        const SizedBox(height: 8),
        Center(child: Text('v${AppConfig.appVersion}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary))),
      ]),
    );
  }

  Widget _moreItem(IconData icon, String title, String sub) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: ListTile(
      leading: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppTheme.primary, size: 20)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: AppTheme.textSecondary),
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: () {},
    ),
  );

  // Helpers
  Color _typeColor(String t) => t == 'wholesaler' ? const Color(0xFF7B1FA2) : t == 'distributor' ? const Color(0xFFE65100) : AppTheme.primary;
  IconData _typeIcon(String t) => t == 'wholesaler' ? Icons.warehouse : t == 'distributor' ? Icons.local_shipping : Icons.store;

  Widget _miniTag(String l, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(3)),
    child: Text(l, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: c)),
  );
}
