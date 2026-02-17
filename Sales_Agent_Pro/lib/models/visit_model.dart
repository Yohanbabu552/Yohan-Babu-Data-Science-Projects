/// Visit tracking model
class Visit {
  String visitId;
  final String repId;
  final String retailerId;
  final String retailerName;
  String checkInTime;
  String? checkOutTime;
  double latitude;
  double longitude;
  bool locationVerified;
  int distanceMeters;
  String? transcriptSummary;
  bool orderIntent;
  String orderDetails;
  List<String> productsDiscussed;
  List<String> nextSteps;
  String repNotes;
  List<String> photos;
  bool qrScanned;
  String status; // active, completed
  String? checkInPhotoPath; // Photo proof at check-in
  bool autoRecordingStarted;

  Visit({
    required this.visitId,
    required this.repId,
    required this.retailerId,
    required this.retailerName,
    required this.checkInTime,
    this.checkOutTime,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.locationVerified = false,
    this.distanceMeters = 0,
    this.transcriptSummary,
    this.orderIntent = false,
    this.orderDetails = '',
    this.productsDiscussed = const [],
    this.nextSteps = const [],
    this.repNotes = '',
    this.photos = const [],
    this.qrScanned = false,
    this.status = 'active',
    this.checkInPhotoPath,
    this.autoRecordingStarted = false,
  });

  int get durationMinutes {
    if (checkOutTime == null) {
      return DateTime.now().difference(DateTime.parse(checkInTime)).inMinutes;
    }
    return DateTime.parse(checkOutTime!).difference(DateTime.parse(checkInTime)).inMinutes;
  }

  Duration get durationDuration {
    if (checkOutTime == null) {
      return DateTime.now().difference(DateTime.parse(checkInTime));
    }
    return DateTime.parse(checkOutTime!).difference(DateTime.parse(checkInTime));
  }

  Map<String, dynamic> toJson() => {
    'visit_id': visitId,
    'rep_id': repId,
    'retailer_id': retailerId,
    'retailer_name': retailerName,
    'check_in_time': checkInTime,
    'check_out_time': checkOutTime,
    'latitude': latitude,
    'longitude': longitude,
    'location_verified': locationVerified,
    'distance_meters': distanceMeters,
    'transcript_summary': transcriptSummary,
    'order_intent': orderIntent,
    'order_details': orderDetails,
    'products_discussed': productsDiscussed,
    'next_steps': nextSteps,
    'rep_notes': repNotes,
    'photos': photos,
    'qr_scanned': qrScanned,
    'status': status,
    'check_in_photo': checkInPhotoPath,
    'auto_recording_started': autoRecordingStarted,
  };

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
    visitId: json['visit_id'] ?? '',
    repId: json['rep_id'] ?? '',
    retailerId: json['retailer_id'] ?? '',
    retailerName: json['retailer_name'] ?? '',
    checkInTime: json['check_in_time'] ?? DateTime.now().toIso8601String(),
    checkOutTime: json['check_out_time'],
    latitude: (json['latitude'] ?? 0).toDouble(),
    longitude: (json['longitude'] ?? 0).toDouble(),
    locationVerified: json['location_verified'] ?? false,
    distanceMeters: json['distance_meters'] ?? 0,
    transcriptSummary: json['transcript_summary'],
    orderIntent: json['order_intent'] ?? false,
    orderDetails: json['order_details'] ?? '',
    productsDiscussed: List<String>.from(json['products_discussed'] ?? []),
    nextSteps: List<String>.from(json['next_steps'] ?? []),
    repNotes: json['rep_notes'] ?? '',
    photos: List<String>.from(json['photos'] ?? []),
    qrScanned: json['qr_scanned'] ?? false,
    status: json['status'] ?? 'active',
    checkInPhotoPath: json['check_in_photo'],
    autoRecordingStarted: json['auto_recording_started'] ?? false,
  );
}
