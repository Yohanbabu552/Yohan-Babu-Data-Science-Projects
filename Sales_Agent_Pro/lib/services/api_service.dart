import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Central API service - all n8n webhook calls go through here
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  // ============ GPS CHECK-IN ============

  Future<Map<String, dynamic>> checkIn({
    required String repId,
    required String repName,
    required String retailerId,
    required String retailerName,
    required double latitude,
    required double longitude,
    double retailerLatitude = 0,
    double retailerLongitude = 0,
    String checkInType = 'check_in',
    String? photoBase64,
    int distanceMeters = 0,
    bool locationVerified = false,
  }) async {
    return _post(AppConfig.checkInUrl, {
      'rep_id': repId,
      'rep_name': repName,
      'retailer_id': retailerId,
      'retailer_name': retailerName,
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'retailer_latitude': retailerLatitude.toString(),
      'retailer_longitude': retailerLongitude.toString(),
      'check_in_type': checkInType,
      'photo_proof': photoBase64 ?? '',
      'distance_meters': distanceMeters,
      'location_verified': locationVerified,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, dynamic>> checkOut({
    required String repId,
    required String repName,
    required String retailerId,
    required String retailerName,
    required double latitude,
    required double longitude,
  }) async {
    return checkIn(
      repId: repId,
      repName: repName,
      retailerId: retailerId,
      retailerName: retailerName,
      latitude: latitude,
      longitude: longitude,
      checkInType: 'check_out',
    );
  }

  // ============ CALL TRANSCRIPTION ============

  Future<Map<String, dynamic>> transcribeCall({
    required String repId,
    required String repName,
    required String retailerId,
    required String retailerName,
    required String visitId,
    String? audioUrl,
    String? audioBase64,
    String language = 'hi',
    String notes = '',
    List<String> productsDiscussed = const [],
    int durationSeconds = 0,
  }) async {
    return _post(AppConfig.transcribeUrl, {
      'rep_id': repId,
      'rep_name': repName,
      'retailer_id': retailerId,
      'retailer_name': retailerName,
      'visit_id': visitId,
      'audio_url': audioUrl ?? '',
      'audio_base64': audioBase64 ?? '',
      'language': language,
      'notes': notes,
      'products_discussed': productsDiscussed,
      'duration_seconds': durationSeconds,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ============ VISIT SUMMARY ============

  Future<Map<String, dynamic>> submitVisitSummary({
    required String repId,
    required String repName,
    required String retailerId,
    required String retailerName,
    required String visitId,
    required String checkInTime,
    String? checkOutTime,
    required double latitude,
    required double longitude,
    bool locationVerified = false,
    String transcriptSummary = '',
    bool orderIntent = false,
    String orderDetails = '',
    List<String> productsDiscussed = const [],
    List<String> nextSteps = const [],
    String repNotes = '',
    List<String> photos = const [],
    bool qrScanned = false,
    int distanceMeters = 0,
    int dwellTimeMinutes = 0,
  }) async {
    return _post(AppConfig.visitSummaryUrl, {
      'rep_id': repId,
      'rep_name': repName,
      'retailer_id': retailerId,
      'retailer_name': retailerName,
      'visit_id': visitId,
      'check_in_time': checkInTime,
      'check_out_time': checkOutTime ?? DateTime.now().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'location_verified': locationVerified,
      'distance_meters': distanceMeters,
      'dwell_time_minutes': dwellTimeMinutes,
      'transcript_summary': transcriptSummary,
      'order_intent': orderIntent,
      'order_details': orderDetails,
      'products_discussed': productsDiscussed,
      'next_steps': nextSteps,
      'rep_notes': repNotes,
      'photos': photos,
      'qr_scanned': qrScanned,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ============ MANAGER DASHBOARD ============

  Future<Map<String, dynamic>> getTeamStatus(String managerId) async {
    return _post(AppConfig.dashboardUrl, {
      'action': 'team_status',
      'manager_id': managerId,
    });
  }

  Future<Map<String, dynamic>> getVisitLog({
    String? repId,
    String? dateFrom,
    String? dateTo,
  }) async {
    return _post(AppConfig.dashboardUrl, {
      'action': 'visit_log',
      'rep_id': repId ?? 'ALL',
      'date_from': dateFrom ?? DateTime.now().toIso8601String().split('T')[0],
      'date_to': dateTo ?? DateTime.now().toIso8601String().split('T')[0],
    });
  }

  // ============ NEXT BEST ACTION ============

  Future<Map<String, dynamic>> getNextBestAction({
    required String repId,
    required String repName,
    required String retailerId,
    required String retailerName,
    String retailerType = 'retailer',
    String retailerSize = 'medium',
  }) async {
    return _post(AppConfig.nextActionUrl, {
      'rep_id': repId,
      'rep_name': repName,
      'retailer_id': retailerId,
      'retailer_name': retailerName,
      'retailer_type': retailerType,
      'retailer_size': retailerSize,
    });
  }

  // ============ RETAILER LOOKUP ============

  Future<Map<String, dynamic>> searchRetailers(String query) async {
    return _post(AppConfig.retailerLookupUrl, {
      'action': 'search',
      'query': query,
    });
  }

  Future<Map<String, dynamic>> findNearbyRetailers({
    required double latitude,
    required double longitude,
    double radiusKm = 5,
  }) async {
    return _post(AppConfig.retailerLookupUrl, {
      'action': 'nearby',
      'latitude': latitude,
      'longitude': longitude,
      'radius_km': radiusKm,
    });
  }

  // ============ HELPERS ============

  Future<Map<String, dynamic>> _post(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 120));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          return jsonDecode(response.body) as Map<String, dynamic>;
        } catch (_) {
          return {'success': true, 'raw': response.body};
        }
      } else {
        return {
          'success': false,
          'error': 'Server error: ${response.statusCode}',
          'body': response.body,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: $e',
      };
    }
  }
}
