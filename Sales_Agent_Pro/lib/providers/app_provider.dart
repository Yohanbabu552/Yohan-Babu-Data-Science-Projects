import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;
import '../models/rep_model.dart';
import '../models/retailer_model.dart';
import '../models/visit_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/nearby_shops_service.dart';
import '../config/app_config.dart';

class AppProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final LocationService _location = LocationService();
  final NearbyShopsService _nearbyService = NearbyShopsService();

  // State
  SalesRep? _currentRep;
  Visit? _activeVisit;
  Position? _currentPosition;
  Retailer? _selectedRetailer;
  bool _isLoading = false;
  String? _errorMessage;
  List<Visit> _todayVisits = [];
  List<Retailer> _retailers = [];

  // Nearby shops state
  List<Retailer> _nearbyShops = [];
  bool _showNearbyShops = true; // default to showing nearby shops
  bool _isLoadingNearby = false;
  String? _nearbyError;

  // Auto-recording state
  final AudioRecorder _recorder = AudioRecorder();
  bool _isAutoRecording = false;
  Timer? _recordingTimer;
  Duration _recordingDuration = Duration.zero;
  String? _autoRecordingPath;
  Uint8List? _autoRecordingBytes;
  bool _autoRecordingCaptured = false;

  // Getters
  SalesRep? get currentRep => _currentRep;
  Visit? get activeVisit => _activeVisit;
  bool get hasActiveVisit => _activeVisit != null;
  Position? get currentPosition => _currentPosition;
  Retailer? get selectedRetailer => _selectedRetailer;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Visit> get todayVisits => _todayVisits;
  bool get isAutoRecording => _isAutoRecording;
  Duration get recordingDuration => _recordingDuration;

  // Nearby shops getters
  List<Retailer> get nearbyShops => _nearbyShops;
  bool get showNearbyShops => _showNearbyShops;
  bool get isLoadingNearby => _isLoadingNearby;
  String? get nearbyError => _nearbyError;

  /// Returns combined list: demo retailers + nearby shops (if toggle is on)
  List<Retailer> get retailers {
    if (!_showNearbyShops) return _retailers;
    // Merge: demo retailers first, then nearby shops (deduplicated by proximity)
    final combined = <Retailer>[..._retailers];
    for (final shop in _nearbyShops) {
      // Skip if a demo retailer is within 50m of this nearby shop
      final isDuplicate = _retailers.any((r) =>
        _location.calculateDistance(r.latitude, r.longitude, shop.latitude, shop.longitude) < 50
      );
      if (!isDuplicate) combined.add(shop);
    }
    return combined;
  }

  // ============ AUTH ============

  Future<void> login(SalesRep rep) async {
    _currentRep = rep;
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('rep_data', jsonEncode(rep.toJson()));
    _loadDemoRetailers();
    notifyListeners();
  }

  Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('rep_data');
    if (data != null) {
      _currentRep = SalesRep.fromJson(jsonDecode(data));
      _loadDemoRetailers();
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentRep = null;
    _activeVisit = null;
    _todayVisits = [];
    _nearbyShops = [];
    await _stopAutoRecording();
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('rep_data');
    notifyListeners();
  }

  void _loadDemoRetailers() {
    _retailers = AppConfig.demoRetailers.map((r) => Retailer.fromJson(r)).toList();
  }

  // ============ LOCATION ============

  Future<Position?> refreshLocation() async {
    _currentPosition = await _location.getCurrentPosition();
    notifyListeners();
    return _currentPosition;
  }

  double? getDistanceToRetailer(Retailer retailer) {
    if (_currentPosition == null) return null;
    return _location.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      retailer.latitude,
      retailer.longitude,
    );
  }

  bool isWithinGeofence(Retailer retailer) {
    if (_currentPosition == null) return false;
    // Nearby shops get a relaxed geofence since they're discovered by proximity
    if (retailer.isNearbyShop) {
      final dist = _location.calculateDistance(
        _currentPosition!.latitude, _currentPosition!.longitude,
        retailer.latitude, retailer.longitude,
      );
      return dist <= AppConfig.nearbyShopGeofenceMeters;
    }
    return _location.isWithinGeofence(_currentPosition!, retailer.latitude, retailer.longitude);
  }

  // ============ NEARBY SHOPS ============

  void toggleNearbyShops(bool value) {
    _showNearbyShops = value;
    notifyListeners();
    if (value && _nearbyShops.isEmpty && _currentPosition != null) {
      fetchNearbyShops();
    }
  }

  Future<void> fetchNearbyShops() async {
    if (_currentPosition == null) return;

    _isLoadingNearby = true;
    _nearbyError = null;
    notifyListeners();

    try {
      _nearbyShops = await _nearbyService.fetchNearbyShops(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radiusMeters: AppConfig.nearbySearchRadiusMeters,
        limit: AppConfig.nearbyShopsLimit,
      );
      if (_nearbyShops.isEmpty) {
        _nearbyError = 'No shops found nearby. Try increasing radius.';
      }
    } catch (e) {
      _nearbyError = 'Failed to fetch nearby shops: $e';
    }

    _isLoadingNearby = false;
    notifyListeners();
  }

  // ============ RETAILER ============

  void selectRetailer(Retailer retailer) {
    _selectedRetailer = retailer;
    notifyListeners();
  }

  // ============ CHECK-IN ============

  Future<Map<String, dynamic>> performCheckIn({
    required Retailer retailer,
    String? photoBase64,
  }) async {
    if (_currentRep == null || _currentPosition == null) {
      return {'success': false, 'error': 'No rep or location'};
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final distance = _location.calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      retailer.latitude,
      retailer.longitude,
    );
    // Nearby shops use relaxed geofence
    final maxRange = retailer.isNearbyShop
        ? AppConfig.nearbyShopGeofenceMeters
        : AppConfig.geofenceRadiusMeters;
    final verified = distance <= maxRange;

    final result = await _api.checkIn(
      repId: _currentRep!.id,
      repName: _currentRep!.name,
      retailerId: retailer.id,
      retailerName: retailer.name,
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      retailerLatitude: retailer.latitude,
      retailerLongitude: retailer.longitude,
      photoBase64: photoBase64,
      distanceMeters: distance.round(),
      locationVerified: verified,
    );

    if (result['success'] != false) {
      _activeVisit = Visit(
        visitId: result['visit_id'] ?? 'V-${DateTime.now().millisecondsSinceEpoch}',
        repId: _currentRep!.id,
        retailerId: retailer.id,
        retailerName: retailer.name,
        checkInTime: DateTime.now().toIso8601String(),
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        locationVerified: verified,
        distanceMeters: distance.round(),
        checkInPhotoPath: photoBase64 != null ? 'captured' : null,
      );
      _selectedRetailer = retailer;

      // Start auto-recording
      await _startAutoRecording();
    } else {
      _errorMessage = result['error'] ?? 'Check-in failed';
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  // ============ AUTO RECORDING ============

  Future<void> _startAutoRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        debugPrint('Microphone permission denied for auto-recording');
        return;
      }

      if (kIsWeb) {
        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.opus, bitRate: 128000, sampleRate: 44100),
          path: '',
        );
      } else {
        final path = '/tmp/auto_record_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _recorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
          path: path,
        );
        _autoRecordingPath = path;
      }

      _isAutoRecording = true;
      _recordingDuration = Duration.zero;
      _autoRecordingCaptured = false;
      _activeVisit?.autoRecordingStarted = true;

      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _recordingDuration += const Duration(seconds: 1);
        notifyListeners();
      });

      notifyListeners();
    } catch (e) {
      debugPrint('Auto-recording failed to start: $e');
    }
  }

  Future<void> _stopAutoRecording() async {
    _recordingTimer?.cancel();

    if (_isAutoRecording) {
      try {
        final path = await _recorder.stop();

        if (kIsWeb && path != null) {
          try {
            final response = await http.get(Uri.parse(path));
            if (response.statusCode == 200 && response.bodyBytes.length > 100) {
              _autoRecordingBytes = response.bodyBytes;
              _autoRecordingCaptured = true;
            }
          } catch (e) {
            debugPrint('Web audio blob fetch failed: $e');
          }
        } else if (!kIsWeb && path != null) {
          _autoRecordingCaptured = true;
          _autoRecordingPath = path;
        }
      } catch (e) {
        debugPrint('Auto-recording stop error: $e');
      }
    }

    _isAutoRecording = false;
    notifyListeners();
  }

  // ============ TRANSCRIPTION ============

  Future<Map<String, dynamic>> transcribeAudio({
    String? audioBase64,
    String language = 'hi',
    String notes = '',
    List<String> productsDiscussed = const [],
    int durationSeconds = 0,
  }) async {
    if (_currentRep == null || _activeVisit == null) {
      return {'success': false, 'error': 'No active visit'};
    }

    _isLoading = true;
    notifyListeners();

    // Use auto-recorded audio if available and no manual audio provided
    String finalAudioBase64 = audioBase64 ?? '';
    if (finalAudioBase64.isEmpty && _autoRecordingCaptured && _autoRecordingBytes != null) {
      finalAudioBase64 = base64Encode(_autoRecordingBytes!);
    }

    final result = await _api.transcribeCall(
      repId: _currentRep!.id,
      repName: _currentRep!.name,
      retailerId: _activeVisit!.retailerId,
      retailerName: _activeVisit!.retailerName,
      visitId: _activeVisit!.visitId,
      audioBase64: finalAudioBase64,
      language: language,
      notes: notes,
      productsDiscussed: productsDiscussed,
      durationSeconds: durationSeconds > 0 ? durationSeconds : _recordingDuration.inSeconds,
    );

    if (result['success'] == true && result['ai_summary'] != null) {
      _activeVisit!.transcriptSummary = result['ai_summary'];
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  void updateTranscriptSummary(String summary) {
    if (_activeVisit != null) {
      _activeVisit!.transcriptSummary = summary;
      notifyListeners();
    }
  }

  // ============ CHECK-OUT ============

  Future<Map<String, dynamic>> performCheckOut({
    String repNotes = '',
    bool orderIntent = false,
    String orderDetails = '',
    List<String> productsDiscussed = const [],
    List<String> nextSteps = const [],
  }) async {
    if (_currentRep == null || _activeVisit == null) {
      return {'success': false, 'error': 'No active visit'};
    }

    _isLoading = true;
    notifyListeners();

    // Stop auto-recording
    await _stopAutoRecording();

    // Refresh location for checkout
    await refreshLocation();

    _activeVisit!.checkOutTime = DateTime.now().toIso8601String();
    _activeVisit!.repNotes = repNotes;
    _activeVisit!.orderIntent = orderIntent;
    _activeVisit!.orderDetails = orderDetails;
    _activeVisit!.productsDiscussed = productsDiscussed;
    _activeVisit!.nextSteps = nextSteps;
    _activeVisit!.status = 'completed';

    final result = await _api.submitVisitSummary(
      repId: _currentRep!.id,
      repName: _currentRep!.name,
      retailerId: _activeVisit!.retailerId,
      retailerName: _activeVisit!.retailerName,
      visitId: _activeVisit!.visitId,
      checkInTime: _activeVisit!.checkInTime,
      checkOutTime: _activeVisit!.checkOutTime,
      latitude: _activeVisit!.latitude,
      longitude: _activeVisit!.longitude,
      locationVerified: _activeVisit!.locationVerified,
      transcriptSummary: _activeVisit!.transcriptSummary ?? '',
      orderIntent: orderIntent,
      orderDetails: orderDetails,
      productsDiscussed: productsDiscussed,
      nextSteps: nextSteps,
      repNotes: repNotes,
      distanceMeters: _activeVisit!.distanceMeters,
      dwellTimeMinutes: _activeVisit!.durationMinutes,
    );

    // Also send checkout event
    await _api.checkOut(
      repId: _currentRep!.id,
      repName: _currentRep!.name,
      retailerId: _activeVisit!.retailerId,
      retailerName: _activeVisit!.retailerName,
      latitude: _currentPosition?.latitude ?? _activeVisit!.latitude,
      longitude: _currentPosition?.longitude ?? _activeVisit!.longitude,
    );

    _todayVisits.add(_activeVisit!);
    _activeVisit = null;
    _selectedRetailer = null;
    _autoRecordingBytes = null;
    _autoRecordingPath = null;
    _autoRecordingCaptured = false;
    _recordingDuration = Duration.zero;

    _isLoading = false;
    notifyListeners();
    return result;
  }

  // ============ CLEANUP ============

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }
}
