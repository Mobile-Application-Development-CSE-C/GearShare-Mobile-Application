class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String toolId;
  final String toolName;
  final String toolImageUrl;
  final String toolLocation;
  final double pricePerDay;
  final DateTime rentalDate;
  final DateTime returnDate;
  final int totalDays;
  final double totalPrice;
  final String bookingStatus; // Confirmed, Active, Completed, Cancelled
  final String returnStatus; // Pending Return, Due Today, Returned
  final String notes;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.toolId,
    required this.toolName,
    required this.toolImageUrl,
    this.toolLocation = 'Pollachi',
    required this.pricePerDay,
    required this.rentalDate,
    required this.returnDate,
    required this.totalDays,
    required this.totalPrice,
    this.bookingStatus = 'Confirmed',
    this.returnStatus = 'Pending Return',
    this.notes = '',
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final rental = DateTime.tryParse((json['rentalDate'] ?? '').toString()) ??
        DateTime.now();
    final ret = DateTime.tryParse((json['returnDate'] ?? '').toString()) ??
        rental.add(const Duration(days: 1));
    return BookingModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      userName: (json['userName'] ?? '').toString(),
      toolId: (json['toolId'] ?? '').toString(),
      toolName: (json['toolName'] ?? '').toString(),
      toolImageUrl: (json['toolImageUrl'] ?? '').toString(),
      toolLocation: (json['toolLocation'] ?? 'Pollachi').toString(),
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble() ?? 0,
      rentalDate: rental,
      returnDate: ret,
      totalDays: (json['totalDays'] as num?)?.toInt() ?? 1,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      bookingStatus: (json['bookingStatus'] ?? 'Confirmed').toString(),
      returnStatus: (json['returnStatus'] ?? 'Pending Return').toString(),
      notes: (json['notes'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) '_id': id,
        'userId': userId,
        'userName': userName,
        'toolId': toolId,
        'toolName': toolName,
        'toolImageUrl': toolImageUrl,
        'toolLocation': toolLocation,
        'pricePerDay': pricePerDay,
        'rentalDate': rentalDate.toIso8601String(),
        'returnDate': returnDate.toIso8601String(),
        'totalDays': totalDays,
        'totalPrice': totalPrice,
        'bookingStatus': bookingStatus,
        'returnStatus': returnStatus,
        'notes': notes,
      };

  BookingModel copyWith({
    String? id,
    String? bookingStatus,
    String? returnStatus,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId,
      userName: userName,
      toolId: toolId,
      toolName: toolName,
      toolImageUrl: toolImageUrl,
      toolLocation: toolLocation,
      pricePerDay: pricePerDay,
      rentalDate: rentalDate,
      returnDate: returnDate,
      totalDays: totalDays,
      totalPrice: totalPrice,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      returnStatus: returnStatus ?? this.returnStatus,
      notes: notes,
      createdAt: createdAt,
    );
  }
}
