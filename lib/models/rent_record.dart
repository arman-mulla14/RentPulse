import '../models/hosteller.dart';

class RentRecord {
  final String id;
  final String hostellerId;
  final String hostellerName;
  final String? roomNumber; // Added roomNumber
  final String monthYear;
  final double amount;
  final PaymentStatus status;
  final DateTime recordDate;

  RentRecord({
    required this.id,
    required this.hostellerId,
    required this.hostellerName,
    this.roomNumber,
    required this.monthYear,
    required this.amount,
    required this.status,
    required this.recordDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hostellerId': hostellerId,
      'hostellerName': hostellerName,
      'roomNumber': roomNumber,
      'monthYear': monthYear,
      'amount': amount,
      'status': status.name,
      'recordDate': recordDate.toIso8601String(),
    };
  }

  factory RentRecord.fromJson(Map<String, dynamic> json) {
    return RentRecord(
      id: json['id'],
      hostellerId: json['hostellerId'],
      hostellerName: json['hostellerName'],
      roomNumber: json['roomNumber'],
      monthYear: json['monthYear'],
      amount: json['amount'],
      status: PaymentStatus.values.firstWhere((e) => e.name == json['status']),
      recordDate: DateTime.parse(json['recordDate']),
    );
  }
}
