class UserInfo {
  final String name;
  final String email;
  final String phone;
  final String phoneNumber;
  final String countryCode;

  UserInfo({
    required this.name,
    required this.email,
    required this.phone,
    required this.phoneNumber,
    required this.countryCode,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    phoneNumber: json['phoneNumber'] as String? ?? '',
    countryCode: json['countryCode'] as String? ?? '',
  );
}

class ScanTicketResponse {
  final String status;
  final String message;
  final ScanTicketData? data;

  ScanTicketResponse({required this.status, required this.message, this.data});

  factory ScanTicketResponse.fromJson(Map<String, dynamic> json) =>
      ScanTicketResponse(
        status: json['status'] as String? ?? '',
        message: json['message'] as String? ?? json['error'] as String? ?? '',

        data: json['data'] != null
            ? ScanTicketData.fromJson(
                json['data'] as Map<String, dynamic>? ?? {},
              )
            : null,
      );

  bool get isSuccess => status == 'success';
}

class ScanTicketData {
  final String ticketId;
  final String sessionId;
  final String eventId;
  final String userId;
  final String seatCategory;
  final double ticketPrice;
  final String status;
  final String entryStatus;
  final int peopleAllowed;
  final int peopleEntered;
  final int peopleRemaining;
  final UserInfo userInfo;
  final SessionInfo sessionInfo;
  final CouponInfo? couponInfo;
  final DateTime scannedAt;

  ScanTicketData({
    required this.ticketId,
    required this.sessionId,
    required this.eventId,
    required this.userId,
    required this.seatCategory,
    required this.ticketPrice,
    required this.status,
    required this.entryStatus,
    required this.peopleAllowed,
    required this.peopleEntered,
    required this.peopleRemaining,
    required this.userInfo,
    required this.sessionInfo,
    this.couponInfo,
    required this.scannedAt,
  });

  factory ScanTicketData.fromJson(Map<String, dynamic> json) => ScanTicketData(
    ticketId: json['ticketId'] as String? ?? '',
    sessionId: json['sessionId'] as String? ?? '',
    eventId: json['eventId'] as String? ?? '',
    userId: json['userId'] as String? ?? '',
    seatCategory: json['seatCategory'] as String? ?? '',
    ticketPrice: (json['ticketPrice'] as num).toDouble(),
    status: json['status'] as String? ?? '',
    entryStatus: json['entryStatus'] as String? ?? '',
    peopleAllowed: json['peopleAllowed'] as int? ?? 0,
    peopleEntered: json['peopleEntered'] as int? ?? 0,
    peopleRemaining: json['peopleRemaining'] as int? ?? 0,
    userInfo: UserInfo.fromJson(
      json['userInfo'] as Map<String, dynamic>? ?? {},
    ),
    sessionInfo: SessionInfo.fromJson(
      json['sessionInfo'] as Map<String, dynamic>? ?? {},
    ),
    couponInfo: json['couponInfo'] != null
        ? CouponInfo.fromJson(json['couponInfo'] as Map<String, dynamic>? ?? {})
        : null,
    scannedAt: DateTime.parse(json['scannedAt'] as String? ?? ''),
  );

  bool get isCompleted => entryStatus == 'COMPLETED';
  bool get isPending => entryStatus == 'PENDING';
  bool get isActive => status == 'ACTIVE';
}

class CouponInfo {
  final bool hasCouponApplied;
  final String couponCode;
  final double originalAmount;
  final double discountAmount;
  final double finalAmount;
  final DateTime appliedAt;

  CouponInfo({
    required this.hasCouponApplied,
    required this.couponCode,
    required this.originalAmount,
    required this.discountAmount,
    required this.finalAmount,
    required this.appliedAt,
  });

  factory CouponInfo.fromJson(Map<String, dynamic> json) => CouponInfo(
    hasCouponApplied: json['hasCouponApplied'] is bool
        ? json['hasCouponApplied'] as bool? ?? false
        : false,
    couponCode: json['couponCode'] as String? ?? '',
    originalAmount: (json['originalAmount'] as num).toDouble(),
    discountAmount: (json['discountAmount'] as num).toDouble(),
    finalAmount: (json['finalAmount'] as num).toDouble(),
    appliedAt: json['appliedAt'] != null
        ? DateTime.parse(json['appliedAt'] as String? ?? '')
        : DateTime.now(),
  );

  bool get hasDiscount => discountAmount > 0;
}

class CategoryInfo {
  final String seatCategory;
  final List<TicketInfo> tickets;
  final int totalTickets;
  final int enteredTickets;
  final int remainingTickets;
  final int totalPeople;
  final int enteredPeople;
  final int remainingPeople;

  CategoryInfo({
    required this.seatCategory,
    required this.tickets,
    required this.totalTickets,
    required this.enteredTickets,
    required this.remainingTickets,
    required this.totalPeople,
    required this.enteredPeople,
    required this.remainingPeople,
  });

  factory CategoryInfo.fromJson(Map<String, dynamic> json) => CategoryInfo(
    seatCategory: json['seatCategory'] as String? ?? '',
    tickets: (json['tickets'] as List? ?? [])
        .map((e) => TicketInfo.fromJson(e as Map<String, dynamic>? ?? {}))
        .toList(),
    totalTickets: json['totalTickets'] as int? ?? 0,
    enteredTickets: json['enteredTickets'] as int? ?? 0,
    remainingTickets: json['remainingTickets'] as int? ?? 0,
    totalPeople: json['totalPeople'] as int? ?? 0,
    enteredPeople: json['enteredPeople'] as int? ?? 0,
    remainingPeople: json['remainingPeople'] as int? ?? 0,
  );
}

class SessionInfo {
  final int totalTickets;
  final int enteredTickets;
  final int remainingTickets;
  final int totalPeople;
  final int enteredPeople;
  final int remainingPeople;
  final List<TicketInfo> tickets;
  final List<CategoryInfo> categories;

  SessionInfo({
    required this.totalTickets,
    required this.enteredTickets,
    required this.remainingTickets,
    required this.totalPeople,
    required this.enteredPeople,
    required this.remainingPeople,
    required this.tickets,
    required this.categories,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) => SessionInfo(
    totalTickets: json['totalTickets'] as int? ?? 0,
    enteredTickets: json['enteredTickets'] as int? ?? 0,
    remainingTickets: json['remainingTickets'] as int? ?? 0,
    totalPeople: json['totalPeople'] as int? ?? 0,
    enteredPeople: json['enteredPeople'] as int? ?? 0,
    remainingPeople: json['remainingPeople'] as int? ?? 0,
    tickets: (json['tickets'] as List? ?? [])
        .map((e) => TicketInfo.fromJson(e as Map<String, dynamic>? ?? {}))
        .toList(),
    categories: (json['categories'] as List? ?? [])
        .map((e) => CategoryInfo.fromJson(e as Map<String, dynamic>? ?? {}))
        .toList(),
  );
}

class TicketInfo {
  final String ticketId;
  final String seatCategory;
  final int peopleAllowed;
  final int peopleEntered;
  final String entryStatus;

  TicketInfo({
    required this.ticketId,
    required this.seatCategory,
    required this.peopleAllowed,
    required this.peopleEntered,
    required this.entryStatus,
  });

  factory TicketInfo.fromJson(Map<String, dynamic> json) => TicketInfo(
    ticketId: json['ticketId'] as String? ?? '',
    seatCategory: json['seatCategory'] as String? ?? '',
    peopleAllowed: json['peopleAllowed'] as int? ?? 0,
    peopleEntered: json['peopleEntered'] as int? ?? 0,
    entryStatus: json['entryStatus'] as String? ?? '',
  );

  bool get isCompleted => entryStatus == 'COMPLETED';
  bool get isPending => entryStatus == 'PENDING';
}
