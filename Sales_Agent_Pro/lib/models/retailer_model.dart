/// Retailer / Distributor model
class Retailer {
  final String id;
  final String name;
  final String address;
  final String contactPerson;
  final String phone;
  final double latitude;
  final double longitude;
  final String type; // retailer, distributor, wholesaler
  final String size; // small, medium, large
  final String beat; // Monday, Tuesday, etc.
  final double outstanding;
  final double creditLimit;
  final String lastVisitDate;
  final double lastOrderValue;
  final List<String> preferredProducts;

  // Nearby shop fields (from OpenStreetMap)
  final bool isNearbyShop;
  final String osmShopType; // e.g. "convenience", "supermarket", "general"

  Retailer({
    required this.id,
    required this.name,
    this.address = '',
    this.contactPerson = '',
    this.phone = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.type = 'retailer',
    this.size = 'medium',
    this.beat = '',
    this.outstanding = 0.0,
    this.creditLimit = 0.0,
    this.lastVisitDate = '',
    this.lastOrderValue = 0.0,
    this.preferredProducts = const [],
    this.isNearbyShop = false,
    this.osmShopType = '',
  });

  bool get hasOutstanding => outstanding > 0;
  double get creditUsedPercent => creditLimit > 0 ? (outstanding / creditLimit * 100).clamp(0, 100) : 0;

  Map<String, dynamic> toJson() => {
    'retailer_id': id, 'retailer_name': name, 'address': address,
    'contact_person': contactPerson, 'phone': phone,
    'retailer_latitude': latitude, 'retailer_longitude': longitude,
    'retailer_type': type, 'retailer_size': size, 'beat': beat,
    'outstanding': outstanding, 'credit_limit': creditLimit,
    'last_visit_date': lastVisitDate, 'last_order_value': lastOrderValue,
    'preferred_products': preferredProducts,
    'is_nearby_shop': isNearbyShop, 'osm_shop_type': osmShopType,
  };

  factory Retailer.fromJson(Map<String, dynamic> json) => Retailer(
    id: json['retailer_id'] ?? json['id'] ?? '',
    name: json['retailer_name'] ?? json['name'] ?? '',
    address: json['address'] ?? '',
    contactPerson: json['contact_person'] ?? '',
    phone: json['phone'] ?? '',
    latitude: (json['retailer_latitude'] ?? json['latitude'] ?? 0).toDouble(),
    longitude: (json['retailer_longitude'] ?? json['longitude'] ?? 0).toDouble(),
    type: json['retailer_type'] ?? json['type'] ?? 'retailer',
    size: json['retailer_size'] ?? json['size'] ?? 'medium',
    beat: json['beat'] ?? '',
    outstanding: (json['outstanding'] ?? 0).toDouble(),
    creditLimit: (json['credit_limit'] ?? 0).toDouble(),
    lastVisitDate: json['last_visit_date'] ?? '',
    lastOrderValue: (json['last_order_value'] ?? 0).toDouble(),
    preferredProducts: List<String>.from(json['preferred_products'] ?? []),
    isNearbyShop: json['is_nearby_shop'] ?? false,
    osmShopType: json['osm_shop_type'] ?? '',
  );
}
