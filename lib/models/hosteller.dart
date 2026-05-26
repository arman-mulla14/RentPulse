class Hosteller {
  final String id;
  final String name;
  final String roomNumber;
  final String phoneNumber;
  final String whatsappNumber;
  final String parentNumber;
  final double monthlyRent;
  final DateTime nextDueDate;
  final PaymentStatus status;
  final String? profileImageUrl;
  final String? aadhaarCardPath;
  final double advanceDeposit;

  Hosteller({
    required this.id,
    required this.name,
    required this.roomNumber,
    required this.phoneNumber,
    required this.whatsappNumber,
    required this.parentNumber,
    required this.monthlyRent,
    required this.nextDueDate,
    required this.status,
    required this.advanceDeposit,
    this.profileImageUrl,
    this.aadhaarCardPath,
  });

  Hosteller copyWith({
    String? id,
    String? name,
    String? roomNumber,
    String? phoneNumber,
    String? whatsappNumber,
    String? parentNumber,
    double? monthlyRent,
    DateTime? nextDueDate,
    PaymentStatus? status,
    String? profileImageUrl,
    String? aadhaarCardPath,
    double? advanceDeposit,
  }) {
    return Hosteller(
      id: id ?? this.id,
      name: name ?? this.name,
      roomNumber: roomNumber ?? this.roomNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      parentNumber: parentNumber ?? this.parentNumber,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      status: status ?? this.status,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      aadhaarCardPath: aadhaarCardPath ?? this.aadhaarCardPath,
      advanceDeposit: advanceDeposit ?? this.advanceDeposit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'roomNumber': roomNumber,
      'phoneNumber': phoneNumber,
      'whatsappNumber': whatsappNumber,
      'parentNumber': parentNumber,
      'monthlyRent': monthlyRent,
      'nextDueDate': nextDueDate.toIso8601String(),
      'status': status.name,
      'profileImageUrl': profileImageUrl,
      'aadhaarCardPath': aadhaarCardPath,
      'advanceDeposit': advanceDeposit,
    };
  }

  factory Hosteller.fromJson(Map<String, dynamic> json) {
    return Hosteller(
      id: json['id'],
      name: json['name'],
      roomNumber: json['roomNumber'],
      phoneNumber: json['phoneNumber'],
      whatsappNumber: json['whatsappNumber'],
      parentNumber: json['parentNumber'],
      monthlyRent: json['monthlyRent'],
      nextDueDate: DateTime.parse(json['nextDueDate']),
      status: PaymentStatus.values.firstWhere((e) => e.name == json['status']),
      profileImageUrl: json['profileImageUrl'],
      aadhaarCardPath: json['aadhaarCardPath'],
      advanceDeposit: json['advanceDeposit'] ?? 0.0,
    );
  }
}

enum PaymentStatus {
  paid,
  due,
  pending
}
