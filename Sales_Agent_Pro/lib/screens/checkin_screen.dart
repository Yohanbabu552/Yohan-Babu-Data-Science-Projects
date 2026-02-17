import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  bool _isLoadingLocation = true;
  bool _isCheckingIn = false;
  String? _photoBase64;
  bool _photoTaken = false;
  double? _distance;
  bool _inRange = false;
  bool _inWarningZone = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() => _isLoadingLocation = true);
    final provider = context.read<AppProvider>();
    await provider.refreshLocation();
    final retailer = provider.selectedRetailer;
    if (retailer != null && provider.currentPosition != null) {
      _distance = provider.getDistanceToRetailer(retailer);
      // Nearby shops use relaxed geofence (500m) since they're discovered by GPS proximity
      final maxRange = retailer.isNearbyShop
          ? AppConfig.nearbyShopGeofenceMeters
          : AppConfig.geofenceRadiusMeters;
      final warningRange = retailer.isNearbyShop
          ? AppConfig.nearbyShopGeofenceMeters * 1.5
          : AppConfig.warningRadiusMeters;
      _inRange = _distance != null && _distance! <= maxRange;
      _inWarningZone = _distance != null && _distance! <= warningRange && !_inRange;
    }
    if (mounted) setState(() => _isLoadingLocation = false);
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: AppConfig.photoQuality.toInt(), maxWidth: 800);
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        setState(() { _photoBase64 = base64Encode(bytes); _photoTaken = true; });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Camera: $e'), backgroundColor: AppTheme.error));
    }
  }

  Future<void> _performCheckIn() async {
    final provider = context.read<AppProvider>();
    final retailer = provider.selectedRetailer;
    if (retailer == null) return;
    setState(() => _isCheckingIn = true);
    final result = await provider.performCheckIn(retailer: retailer, photoBase64: _photoBase64);
    if (mounted) {
      setState(() => _isCheckingIn = false);
      if (result['success'] != false) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked in! Recording started.'), backgroundColor: AppTheme.success));
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['error'] ?? 'Failed'), backgroundColor: AppTheme.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final retailer = provider.selectedRetailer;
    if (retailer == null) return Scaffold(appBar: AppBar(title: const Text('Check In')), body: const Center(child: Text('No retailer selected')));

    final canCheckIn = !_isLoadingLocation && !_isCheckingIn && _inRange && _photoTaken;

    return Scaffold(
      appBar: AppBar(title: const Text('Check In')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Retailer card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: retailer.isNearbyShop ? const Color(0xFFF0F9FF) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: retailer.isNearbyShop ? const Color(0xFF0EA5E9).withOpacity(0.3) : AppTheme.divider),
            ),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(
                color: retailer.isNearbyShop ? const Color(0xFF0EA5E9).withOpacity(0.1) : AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
                child: Icon(retailer.isNearbyShop ? Icons.near_me : Icons.store,
                  color: retailer.isNearbyShop ? const Color(0xFF0EA5E9) : AppTheme.primary, size: 20)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(retailer.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                  if (retailer.isNearbyShop) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFF0EA5E9).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: const Text('NEARBY', style: TextStyle(fontSize: 8, color: Color(0xFF0EA5E9), fontWeight: FontWeight.w700)),
                  ),
                ]),
                Text(retailer.address, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (retailer.isNearbyShop && retailer.osmShopType.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 2),
                    child: Text('Type: ${retailer.osmShopType}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10))),
              ])),
            ]),
          ),
          const SizedBox(height: 14),

          // Step 1: GPS
          _step(icon: Icons.gps_fixed, title: 'GPS Verification',
            status: _isLoadingLocation ? 'loading' : _inRange ? 'done' : 'fail',
            color: _inRange ? AppTheme.success : _inWarningZone ? AppTheme.warning : AppTheme.error,
            subtitle: _isLoadingLocation ? 'Getting location...'
                : _inRange ? '${_distance?.round()}m away (within ${(retailer.isNearbyShop ? AppConfig.nearbyShopGeofenceMeters : AppConfig.geofenceRadiusMeters).round()}m)'
                : '${_distance?.round() ?? "?"}m away \u2022 Need < ${(retailer.isNearbyShop ? AppConfig.nearbyShopGeofenceMeters : AppConfig.geofenceRadiusMeters).round()}m',
            trailing: !_inRange && !_isLoadingLocation ? _miniBtn(Icons.refresh, 'Retry', _loadLocation) : null,
          ),
          const SizedBox(height: 8),

          // Step 2: Photo
          _step(icon: Icons.camera_alt_outlined, title: 'Shop Photo',
            status: _photoTaken ? 'done' : 'pending',
            color: _photoTaken ? AppTheme.success : AppTheme.textSecondary,
            subtitle: _photoTaken ? 'Photo captured' : 'Snap shop front photo',
            trailing: _photoTaken
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.check_circle, color: AppTheme.success, size: 16),
                    const SizedBox(width: 6),
                    GestureDetector(onTap: kIsWeb ? () => setState(() => _photoTaken = true) : _takePhoto,
                      child: const Text('Retake', style: TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600))),
                  ])
                : _miniBtn(Icons.camera_alt, kIsWeb ? 'Skip' : 'Capture', kIsWeb ? () => setState(() => _photoTaken = true) : _takePhoto),
          ),
          const SizedBox(height: 8),

          // Step 3: Auto-recording
          _step(icon: Icons.mic, title: 'Auto Recording',
            status: 'info', color: AppTheme.primary,
            subtitle: 'Starts automatically on check-in',
            trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: const Text('AUTO', style: TextStyle(fontSize: 9, color: AppTheme.primary, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(height: 20),

          // Button
          SizedBox(height: 46, child: ElevatedButton(
            onPressed: canCheckIn ? _performCheckIn : null,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success, foregroundColor: Colors.white, disabledBackgroundColor: AppTheme.divider,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            child: _isCheckingIn
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(canCheckIn ? Icons.login : Icons.lock_outline, size: 18),
                    const SizedBox(width: 8),
                    Text(!_inRange ? 'Move closer to shop' : !_photoTaken ? 'Take photo first' : 'Check In & Start Recording',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ]),
          )),

          if (!_inRange && !_isLoadingLocation)
            Padding(padding: const EdgeInsets.only(top: 10), child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.04), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.error.withOpacity(0.15))),
              child: Row(children: [
                const Icon(Icons.shield_outlined, color: AppTheme.error, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text('Anti-fraud: Must be within ${(retailer.isNearbyShop ? AppConfig.nearbyShopGeofenceMeters : AppConfig.geofenceRadiusMeters).round()}m of shop.', style: const TextStyle(fontSize: 11, color: AppTheme.error))),
              ]),
            )),
        ]),
      ),
    );
  }

  Widget _step({required IconData icon, required String title, required String status, required Color color, required String subtitle, Widget? trailing}) {
    final isDone = status == 'done';
    final isFail = status == 'fail';
    final isLoading = status == 'loading';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? AppTheme.success.withOpacity(0.4) : isFail ? AppTheme.error.withOpacity(0.25) : AppTheme.divider, width: isDone || isFail ? 1.2 : 1)),
      child: Row(children: [
        Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: isLoading ? Padding(padding: const EdgeInsets.all(7), child: CircularProgressIndicator(strokeWidth: 2, color: color))
              : Icon(isDone ? Icons.check_circle : icon, color: color, size: 17)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 1),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ])),
        if (trailing != null) trailing,
      ]),
    );
  }

  Widget _miniBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(8),
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: AppTheme.primary), const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
