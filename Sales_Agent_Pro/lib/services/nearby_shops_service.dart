import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/retailer_model.dart';

/// Fetches real nearby shops using OpenStreetMap Overpass API (free, no API key)
class NearbyShopsService {
  static final NearbyShopsService _instance = NearbyShopsService._internal();
  factory NearbyShopsService() => _instance;
  NearbyShopsService._internal();

  static const String _overpassUrl = 'https://overpass-api.de/api/interpreter';

  /// Fetch real shops/stores near [latitude],[longitude] within [radiusMeters]
  Future<List<Retailer>> fetchNearbyShops({
    required double latitude,
    required double longitude,
    int radiusMeters = 1000,
    int limit = 50,
  }) async {
    // Overpass QL query: find shops, convenience stores, supermarkets, etc.
    final query = '''
[out:json][timeout:15];
(
  node["shop"](around:$radiusMeters,$latitude,$longitude);
  node["amenity"="marketplace"](around:$radiusMeters,$latitude,$longitude);
  node["office"](around:$radiusMeters,$latitude,$longitude);
);
out body $limit;
''';

    try {
      final response = await http.post(
        Uri.parse(_overpassUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'data=${Uri.encodeComponent(query)}',
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final elements = data['elements'] as List<dynamic>? ?? [];

      final shops = <Retailer>[];
      for (int i = 0; i < elements.length; i++) {
        final e = elements[i] as Map<String, dynamic>;
        final tags = e['tags'] as Map<String, dynamic>? ?? {};
        final lat = (e['lat'] as num?)?.toDouble() ?? 0.0;
        final lon = (e['lon'] as num?)?.toDouble() ?? 0.0;

        if (lat == 0.0 && lon == 0.0) continue;

        final name = tags['name'] ?? tags['brand'] ?? tags['operator'] ?? '';
        if (name.toString().isEmpty) continue; // skip unnamed places

        final shopType = tags['shop'] ?? tags['amenity'] ?? tags['office'] ?? 'shop';
        final address = _buildAddress(tags);

        shops.add(Retailer(
          id: 'OSM-${e['id']}',
          name: name.toString(),
          address: address,
          contactPerson: tags['contact:person'] ?? tags['operator'] ?? '',
          phone: tags['phone'] ?? tags['contact:phone'] ?? '',
          latitude: lat,
          longitude: lon,
          type: _mapShopType(shopType.toString()),
          size: _guessSize(shopType.toString()),
          beat: '',
          outstanding: 0.0,
          creditLimit: 0.0,
          lastVisitDate: '',
          lastOrderValue: 0.0,
          preferredProducts: [],
          isNearbyShop: true,
          osmShopType: shopType.toString(),
        ));
      }

      return shops;
    } catch (e) {
      return [];
    }
  }

  String _buildAddress(Map<String, dynamic> tags) {
    final parts = <String>[];
    if (tags['addr:housename'] != null) parts.add(tags['addr:housename']);
    if (tags['addr:housenumber'] != null) parts.add(tags['addr:housenumber']);
    if (tags['addr:street'] != null) parts.add(tags['addr:street']);
    if (tags['addr:suburb'] != null) parts.add(tags['addr:suburb']);
    if (tags['addr:city'] != null) parts.add(tags['addr:city']);
    if (parts.isEmpty && tags['address'] != null) return tags['address'];
    return parts.isNotEmpty ? parts.join(', ') : 'Nearby shop';
  }

  String _mapShopType(String osmType) {
    const wholesalerTypes = {'wholesale', 'warehouse', 'trade'};
    const distributorTypes = {'department_store', 'mall', 'supermarket'};
    if (wholesalerTypes.contains(osmType)) return 'wholesaler';
    if (distributorTypes.contains(osmType)) return 'distributor';
    return 'retailer';
  }

  String _guessSize(String osmType) {
    const largeTypes = {'supermarket', 'department_store', 'mall', 'wholesale', 'warehouse'};
    const mediumTypes = {'general', 'convenience', 'variety_store', 'marketplace'};
    if (largeTypes.contains(osmType)) return 'large';
    if (mediumTypes.contains(osmType)) return 'medium';
    return 'small';
  }
}
