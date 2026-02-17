/// Sales Representative model
class SalesRep {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String region;
  final String managerId;
  final bool isManager;
  final String password;
  final String designation;
  final double targetMonthly;
  final double achievedMonthly;

  SalesRep({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.region = '',
    this.managerId = '',
    this.isManager = false,
    this.password = '',
    this.designation = '',
    this.targetMonthly = 0.0,
    this.achievedMonthly = 0.0,
  });

  double get targetPercent => targetMonthly > 0 ? (achievedMonthly / targetMonthly * 100).clamp(0, 200) : 0;

  Map<String, dynamic> toJson() => {
    'rep_id': id, 'rep_name': name, 'email': email, 'phone': phone,
    'region': region, 'manager_id': managerId, 'is_manager': isManager,
    'designation': designation, 'target_monthly': targetMonthly, 'achieved_monthly': achievedMonthly,
  };

  factory SalesRep.fromJson(Map<String, dynamic> json) => SalesRep(
    id: json['rep_id'] ?? json['id'] ?? '',
    name: json['rep_name'] ?? json['name'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    region: json['region'] ?? '',
    managerId: json['manager_id'] ?? '',
    isManager: json['is_manager'] ?? false,
    password: json['password'] ?? '',
    designation: json['designation'] ?? '',
    targetMonthly: (json['target_monthly'] ?? 0.0).toDouble(),
    achievedMonthly: (json['achieved_monthly'] ?? 0.0).toDouble(),
  );
}
