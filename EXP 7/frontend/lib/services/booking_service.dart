import '../models/booking_model.dart';
import '../models/tool_model.dart';
import '../models/user_model.dart';
import '../utils/api_config.dart';
import '../utils/date_formatter.dart';
import 'api_service.dart';

class BookingService {
  static Future<BookingModel> createBooking({
    required UserModel user,
    required ToolModel tool,
    required DateTime rentalDate,
    required DateTime returnDate,
    String notes = '',
  }) async {
    final days = DateFormatter.calculateRentalDays(rentalDate, returnDate);
    final totalPrice = days * tool.pricePerDay;

    final res = await ApiService.post(ApiConfig.bookingsEndpoint, {
      'userId': user.id,
      'userName': user.name,
      'toolId': tool.id,
      'toolName': tool.name,
      'toolImageUrl': tool.imageUrl,
      'toolLocation': tool.location,
      'pricePerDay': tool.pricePerDay,
      'rentalDate': rentalDate.toIso8601String(),
      'returnDate': returnDate.toIso8601String(),
      'totalDays': days,
      'totalPrice': totalPrice,
      'notes': notes.trim(),
    });

    return BookingModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<List<BookingModel>> fetchUserBookings(String userId) async {
    final res = await ApiService.get('${ApiConfig.bookingsEndpoint}/user/$userId');
    final list = (res['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<BookingModel> updateBookingStatus({
    required String bookingId,
    String? bookingStatus,
    String? returnStatus,
  }) async {
    final body = <String, dynamic>{};
    if (bookingStatus != null) body['bookingStatus'] = bookingStatus;
    if (returnStatus != null) body['returnStatus'] = returnStatus;

    final res = await ApiService.put(
      '${ApiConfig.bookingsEndpoint}/$bookingId',
      body,
    );
    return BookingModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  static Future<void> deleteBooking(String bookingId) async {
    await ApiService.delete('${ApiConfig.bookingsEndpoint}/$bookingId');
  }
}
