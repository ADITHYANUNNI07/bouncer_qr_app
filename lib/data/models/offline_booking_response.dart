class OfflineBookingResponse {
  OfflineBookingResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory OfflineBookingResponse.fromJson(Map<String, dynamic> json) =>
      OfflineBookingResponse(
        status: json['status'] as String,
        message: json['message'] as String,
        data: OfflineBookingData.fromJson(json['data'] as Map<String, dynamic>),
      );

  final String status;
  final String message;
  final OfflineBookingData data;
}

class OfflineBookingData {
  OfflineBookingData({
    required this.message,
    required this.booking,
  });

  factory OfflineBookingData.fromJson(Map<String, dynamic> json) =>
      OfflineBookingData(
        message: json['message'] as String,
        booking: OfflineBooking.fromJson(json['booking'] as Map<String, dynamic>),
      );

  final String message;
  final OfflineBooking booking;
}

class OfflineBooking {
  OfflineBooking({
    required this.bookingId,
    required this.eventId,
    required this.bouncerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.tickets,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.createdAt,
  });

  factory OfflineBooking.fromJson(Map<String, dynamic> json) => OfflineBooking(
        bookingId: json['bookingId'] as String,
        eventId: json['eventId'] as String,
        bouncerId: json['bouncerId'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        customerEmail: json['customerEmail'] as String,
        tickets: (json['tickets'] as List<dynamic>)
            .map((ticket) => OfflineBookingTicket.fromJson(ticket as Map<String, dynamic>))
            .toList(),
        totalAmount: json['totalAmount'] as int,
        paymentMethod: json['paymentMethod'] as String,
        paymentStatus: json['paymentStatus'] as String,
        status: json['status'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  final String bookingId;
  final String eventId;
  final String bouncerId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final List<OfflineBookingTicket> tickets;
  final int totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String status;
  final DateTime createdAt;
}

class OfflineBookingTicket {
  OfflineBookingTicket({
    required this.seatCategory,
    required this.ticketPrice,
    required this.quantity,
    this.id,
  });

  factory OfflineBookingTicket.fromJson(Map<String, dynamic> json) =>
      OfflineBookingTicket(
        seatCategory: json['seatCategory'] as String,
        ticketPrice: json['ticketPrice'] as int,
        quantity: json['quantity'] as int,
        id: json['_id'] ?? json['id'] as String?,
      );

  final String seatCategory;
  final int ticketPrice;
  final int quantity;
  final String? id;
}

