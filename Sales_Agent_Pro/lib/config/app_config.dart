/// App configuration - n8n webhook endpoints, settings, demo data
class AppConfig {
  static const String n8nBaseUrl = 'https://n8n.iksulalive.com';

  // Webhook endpoints
  static const String checkInUrl = '$n8nBaseUrl/webhook/sales-agent/check-in';
  static const String transcribeUrl = '$n8nBaseUrl/webhook/sales-agent/transcribe';
  static const String visitSummaryUrl = '$n8nBaseUrl/webhook/sales-agent/visit-summary';
  static const String dashboardUrl = '$n8nBaseUrl/webhook/sales-agent/dashboard';
  static const String nextActionUrl = '$n8nBaseUrl/webhook/sales-agent/next-action';
  static const String retailerLookupUrl = '$n8nBaseUrl/webhook/sales-agent/retailer-lookup';

  // GPS settings
  static const double geofenceRadiusMeters = 100.0;
  static const double warningRadiusMeters = 200.0;
  static const int locationTimeoutSeconds = 15;
  static const int locationUpdateIntervalSeconds = 10;

  // Nearby shops settings (OpenStreetMap Overpass API - free, no key needed)
  static const int nearbySearchRadiusMeters = 1000; // 1km default radius
  static const int nearbyShopsLimit = 50; // max shops to fetch
  static const double nearbyShopGeofenceMeters = 500.0; // relaxed geofence for nearby shops

  // Audio & Photo
  static const int maxRecordingMinutes = 60;
  static const int maxPhotos = 5;
  static const double photoQuality = 70;

  // App info
  static const String appName = 'Sales Agent Pro';
  static const String appVersion = '3.0.0';
  static const String companyName = 'Mondelez India';

  // ===== DEMO PRODUCT CATALOG =====
  static final List<Map<String, dynamic>> productCatalog = [
    {'id': 'P001', 'name': 'Cadbury Dairy Milk 50g', 'category': 'Chocolate', 'mrp': 50.0, 'ptr': 42.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P002', 'name': 'Cadbury Dairy Milk 100g', 'category': 'Chocolate', 'mrp': 100.0, 'ptr': 85.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P003', 'name': 'Cadbury 5 Star 40g', 'category': 'Chocolate', 'mrp': 30.0, 'ptr': 25.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P004', 'name': 'Cadbury Perk 15g', 'category': 'Chocolate', 'mrp': 15.0, 'ptr': 12.5, 'unit': 'pcs', 'image': ''},
    {'id': 'P005', 'name': 'Cadbury Gems 18g', 'category': 'Chocolate', 'mrp': 20.0, 'ptr': 17.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P006', 'name': 'Cadbury Celebrations Pack', 'category': 'Gift Pack', 'mrp': 250.0, 'ptr': 210.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P007', 'name': 'Oreo Original 120g', 'category': 'Biscuit', 'mrp': 30.0, 'ptr': 25.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P008', 'name': 'Oreo Double Stuff 137g', 'category': 'Biscuit', 'mrp': 40.0, 'ptr': 34.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P009', 'name': 'Tang Orange 500g', 'category': 'Beverage', 'mrp': 120.0, 'ptr': 100.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P010', 'name': 'Tang Mango 500g', 'category': 'Beverage', 'mrp': 120.0, 'ptr': 100.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P011', 'name': 'Bournvita 500g Jar', 'category': 'Health Drink', 'mrp': 240.0, 'ptr': 200.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P012', 'name': 'Bournvita 1kg Jar', 'category': 'Health Drink', 'mrp': 420.0, 'ptr': 350.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P013', 'name': 'Cadbury Eclairs 480g', 'category': 'Toffee', 'mrp': 150.0, 'ptr': 125.0, 'unit': 'jar', 'image': ''},
    {'id': 'P014', 'name': 'Cadbury Silk 150g', 'category': 'Premium', 'mrp': 180.0, 'ptr': 150.0, 'unit': 'pcs', 'image': ''},
    {'id': 'P015', 'name': 'Cadbury Temptations 72g', 'category': 'Premium', 'mrp': 120.0, 'ptr': 100.0, 'unit': 'pcs', 'image': ''},
  ];

  // ===== DEMO RETAILERS - 15 shops across Hyderabad =====
  static final List<Map<String, dynamic>> demoRetailers = [
    {'retailer_id': 'RET-001', 'retailer_name': 'Pista House General Store', 'address': 'Charminar Road, Old City', 'contact_person': 'Ahmed Khan', 'phone': '+91 9876543210', 'retailer_latitude': 17.3616, 'retailer_longitude': 78.4747, 'retailer_type': 'retailer', 'retailer_size': 'large', 'beat': 'Monday', 'outstanding': 2400.0, 'credit_limit': 50000.0, 'last_visit_date': '2025-02-14', 'last_order_value': 8500.0, 'preferred_products': ['Cadbury Celebrations', 'Oreo', 'Tang']},
    {'retailer_id': 'RET-002', 'retailer_name': 'Magnum Distributors', 'address': 'Road No 12, Banjara Hills', 'contact_person': 'Suresh Reddy', 'phone': '+91 9876543211', 'retailer_latitude': 17.4156, 'retailer_longitude': 78.4487, 'retailer_type': 'distributor', 'retailer_size': 'large', 'beat': 'Monday', 'outstanding': 18500.0, 'credit_limit': 200000.0, 'last_visit_date': '2025-02-13', 'last_order_value': 45000.0, 'preferred_products': ['Dairy Milk', 'Bournvita', '5 Star']},
    {'retailer_id': 'RET-003', 'retailer_name': 'Sri Balaji Stores', 'address': 'Clock Tower, Secunderabad', 'contact_person': 'Venkat Rao', 'phone': '+91 9876543212', 'retailer_latitude': 17.4399, 'retailer_longitude': 78.4983, 'retailer_type': 'retailer', 'retailer_size': 'medium', 'beat': 'Monday', 'outstanding': 0.0, 'credit_limit': 25000.0, 'last_visit_date': '2025-02-10', 'last_order_value': 3200.0, 'preferred_products': ['Gems', 'Perk', 'Eclairs']},
    {'retailer_id': 'RET-004', 'retailer_name': 'Kirana King', 'address': 'Main Road, Ameerpet', 'contact_person': 'Ramesh Kumar', 'phone': '+91 9876543213', 'retailer_latitude': 17.4375, 'retailer_longitude': 78.4483, 'retailer_type': 'retailer', 'retailer_size': 'small', 'beat': 'Tuesday', 'outstanding': 1200.0, 'credit_limit': 15000.0, 'last_visit_date': '2025-02-11', 'last_order_value': 2100.0, 'preferred_products': ['Oreo', 'Tang', 'Bournvita']},
    {'retailer_id': 'RET-005', 'retailer_name': 'Metro Wholesale Center', 'address': 'KPHB Colony, Kukatpally', 'contact_person': 'Priya Sharma', 'phone': '+91 9876543214', 'retailer_latitude': 17.4947, 'retailer_longitude': 78.3996, 'retailer_type': 'wholesaler', 'retailer_size': 'large', 'beat': 'Tuesday', 'outstanding': 42000.0, 'credit_limit': 500000.0, 'last_visit_date': '2025-02-12', 'last_order_value': 125000.0, 'preferred_products': ['Cadbury Range', 'Mondelez Portfolio']},
    {'retailer_id': 'RET-006', 'retailer_name': 'Laxmi Provision Store', 'address': 'SR Nagar Main Road', 'contact_person': 'Lakshmi Devi', 'phone': '+91 9876543215', 'retailer_latitude': 17.4340, 'retailer_longitude': 78.4450, 'retailer_type': 'retailer', 'retailer_size': 'small', 'beat': 'Wednesday', 'outstanding': 800.0, 'credit_limit': 10000.0, 'last_visit_date': '2025-02-08', 'last_order_value': 1500.0, 'preferred_products': ['Perk', 'Gems', 'Eclairs']},
    {'retailer_id': 'RET-007', 'retailer_name': 'Royal Supermarket', 'address': 'Jubilee Hills, Road No 36', 'contact_person': 'Anil Kapoor', 'phone': '+91 9876543216', 'retailer_latitude': 17.4310, 'retailer_longitude': 78.4070, 'retailer_type': 'retailer', 'retailer_size': 'large', 'beat': 'Wednesday', 'outstanding': 5200.0, 'credit_limit': 75000.0, 'last_visit_date': '2025-02-13', 'last_order_value': 12000.0, 'preferred_products': ['Silk', 'Temptations', 'Celebrations']},
    {'retailer_id': 'RET-008', 'retailer_name': 'Sai Kirana & General', 'address': 'Miyapur X Roads', 'contact_person': 'Sai Prasad', 'phone': '+91 9876543217', 'retailer_latitude': 17.4965, 'retailer_longitude': 78.3578, 'retailer_type': 'retailer', 'retailer_size': 'medium', 'beat': 'Thursday', 'outstanding': 0.0, 'credit_limit': 20000.0, 'last_visit_date': '2025-02-09', 'last_order_value': 4500.0, 'preferred_products': ['Dairy Milk', 'Oreo', 'Tang']},
    {'retailer_id': 'RET-009', 'retailer_name': 'Naveen Medical & General', 'address': 'Dilsukhnagar Main Road', 'contact_person': 'Naveen Reddy', 'phone': '+91 9876543218', 'retailer_latitude': 17.3688, 'retailer_longitude': 78.5247, 'retailer_type': 'retailer', 'retailer_size': 'small', 'beat': 'Thursday', 'outstanding': 2100.0, 'credit_limit': 12000.0, 'last_visit_date': '2025-02-07', 'last_order_value': 1800.0, 'preferred_products': ['Bournvita', 'Eclairs']},
    {'retailer_id': 'RET-010', 'retailer_name': 'Fresh Mart Superstore', 'address': 'Madhapur Hi-Tech City', 'contact_person': 'Rajesh Gupta', 'phone': '+91 9876543219', 'retailer_latitude': 17.4486, 'retailer_longitude': 78.3908, 'retailer_type': 'retailer', 'retailer_size': 'large', 'beat': 'Friday', 'outstanding': 8900.0, 'credit_limit': 100000.0, 'last_visit_date': '2025-02-14', 'last_order_value': 28000.0, 'preferred_products': ['Complete Range']},
    {'retailer_id': 'RET-011', 'retailer_name': 'Gokul Traders', 'address': 'Kukatpally Y Junction', 'contact_person': 'Gopal Krishna', 'phone': '+91 9876543220', 'retailer_latitude': 17.4850, 'retailer_longitude': 78.4100, 'retailer_type': 'distributor', 'retailer_size': 'medium', 'beat': 'Friday', 'outstanding': 15000.0, 'credit_limit': 150000.0, 'last_visit_date': '2025-02-12', 'last_order_value': 35000.0, 'preferred_products': ['Dairy Milk Range', 'Biscuits']},
    {'retailer_id': 'RET-012', 'retailer_name': 'A2Z Convenience', 'address': 'Kondapur Beside SBI', 'contact_person': 'Arjun Yadav', 'phone': '+91 9876543221', 'retailer_latitude': 17.4630, 'retailer_longitude': 78.3640, 'retailer_type': 'retailer', 'retailer_size': 'small', 'beat': 'Saturday', 'outstanding': 500.0, 'credit_limit': 8000.0, 'last_visit_date': '2025-02-06', 'last_order_value': 950.0, 'preferred_products': ['5 Star', 'Perk', 'Oreo']},
    {'retailer_id': 'RET-013', 'retailer_name': 'Vijay Wholesale Depot', 'address': 'Begumpet Station Road', 'contact_person': 'Vijay Singh', 'phone': '+91 9876543222', 'retailer_latitude': 17.4440, 'retailer_longitude': 78.4680, 'retailer_type': 'wholesaler', 'retailer_size': 'large', 'beat': 'Saturday', 'outstanding': 55000.0, 'credit_limit': 400000.0, 'last_visit_date': '2025-02-14', 'last_order_value': 95000.0, 'preferred_products': ['Bulk Cadbury', 'Bulk Oreo']},
    {'retailer_id': 'RET-014', 'retailer_name': 'New City Mart', 'address': 'LB Nagar Circle', 'contact_person': 'Mohammed Irfan', 'phone': '+91 9876543223', 'retailer_latitude': 17.3500, 'retailer_longitude': 78.5500, 'retailer_type': 'retailer', 'retailer_size': 'medium', 'beat': 'Monday', 'outstanding': 3200.0, 'credit_limit': 30000.0, 'last_visit_date': '2025-02-10', 'last_order_value': 6800.0, 'preferred_products': ['Tang', 'Bournvita', 'Dairy Milk']},
    {'retailer_id': 'RET-015', 'retailer_name': 'Annapurna Groceries', 'address': 'Tarnaka, OU Colony', 'contact_person': 'Padma Rao', 'phone': '+91 9876543224', 'retailer_latitude': 17.4260, 'retailer_longitude': 78.5310, 'retailer_type': 'retailer', 'retailer_size': 'medium', 'beat': 'Tuesday', 'outstanding': 1800.0, 'credit_limit': 20000.0, 'last_visit_date': '2025-02-11', 'last_order_value': 3500.0, 'preferred_products': ['Oreo', 'Gems', 'Celebrations']},
  ];

  // ===== DEMO SALES REPS (more realistic) =====
  static final List<Map<String, dynamic>> demoReps = [
    {'rep_id': 'REP-001', 'rep_name': 'Babu Yalamanchili', 'email': 'babu@mondelez.com', 'phone': '+91 9000000001', 'region': 'Hyderabad South', 'manager_id': 'MGR-001', 'is_manager': false, 'password': '1234', 'designation': 'Territory Sales Officer', 'target_monthly': 500000.0, 'achieved_monthly': 320000.0},
    {'rep_id': 'REP-002', 'rep_name': 'Kishan Reddy', 'email': 'kishan@mondelez.com', 'phone': '+91 9000000002', 'region': 'Hyderabad North', 'manager_id': 'MGR-001', 'is_manager': false, 'password': '1234', 'designation': 'Territory Sales Officer', 'target_monthly': 450000.0, 'achieved_monthly': 280000.0},
    {'rep_id': 'REP-003', 'rep_name': 'Sunita Mehta', 'email': 'sunita@mondelez.com', 'phone': '+91 9000000004', 'region': 'Hyderabad West', 'manager_id': 'MGR-001', 'is_manager': false, 'password': '1234', 'designation': 'Territory Sales Officer', 'target_monthly': 400000.0, 'achieved_monthly': 310000.0},
    {'rep_id': 'REP-004', 'rep_name': 'Arun Prasad', 'email': 'arun@mondelez.com', 'phone': '+91 9000000005', 'region': 'Hyderabad East', 'manager_id': 'MGR-001', 'is_manager': false, 'password': '1234', 'designation': 'Sales Executive', 'target_monthly': 350000.0, 'achieved_monthly': 190000.0},
    {'rep_id': 'REP-005', 'rep_name': 'Divya Sharma', 'email': 'divya@mondelez.com', 'phone': '+91 9000000006', 'region': 'Secunderabad', 'manager_id': 'MGR-001', 'is_manager': false, 'password': '1234', 'designation': 'Sales Executive', 'target_monthly': 380000.0, 'achieved_monthly': 245000.0},
    {'rep_id': 'MGR-001', 'rep_name': 'Ravi Kumar Singh', 'email': 'ravi@mondelez.com', 'phone': '+91 9000000003', 'region': 'Hyderabad Metro', 'manager_id': '', 'is_manager': true, 'password': '1234', 'designation': 'Area Sales Manager', 'target_monthly': 2500000.0, 'achieved_monthly': 1650000.0},
  ];

  // Beat days mapping
  static const List<String> beatDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  // Today's beat day
  static String get todayBeat {
    final weekday = DateTime.now().weekday;
    if (weekday >= 1 && weekday <= 6) return beatDays[weekday - 1];
    return 'Monday'; // Sunday default
  }
}
