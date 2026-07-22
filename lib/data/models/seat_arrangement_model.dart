class SeatArrangementModel {
  factory SeatArrangementModel.fromJson(Map<String, dynamic> json) =>
      SeatArrangementModel(
        timeBasedPricing: json['timeBasedPricing'],
        category: json['category'] ?? '',
        description: json['description'] ?? '',
        price: json['price'] ?? 0,
        seatType: json['seatType'] ?? 'seat',
        totalTickets: json['totalTickets'] ?? 0,
        isFree: json['isFree'] ?? false,
        ticketCategory: json['ticketCategory'],
        isRedeemable: json['isRedeemable'] ?? false,
        redeemableAmount: json['redeemableAmount'] ?? 0,
        isExclusive: json['isExclusive'] ?? false,
        assignedUsers:
            (json['assignedUsers'] as List<dynamic>?)
                ?.map((user) => AssignedUser.fromJson(user))
                .toList() ??
            [],
        id: json['_id'] ?? json['id'],
        isActive: json['isActive'],
        exclusiveType: json['exclusiveType'],
        defaultList: json['default'],
      );

  SeatArrangementModel({
    this.timeBasedPricing,
    required this.category,
    this.description,
    required this.price,
    required this.seatType,
    required this.totalTickets,
    required this.isFree,
    this.ticketCategory,
    required this.isRedeemable,
    required this.redeemableAmount,
    required this.isExclusive,
    required this.assignedUsers,
    this.id,
    this.isActive,
    this.exclusiveType,
    this.defaultList,
  });
  final String? timeBasedPricing;
  final String category;
  final String? description;
  final int price;
  final String seatType;
  final int totalTickets;
  final bool isFree;
  final String? ticketCategory;
  final bool isRedeemable;
  final int redeemableAmount;
  final bool isExclusive;
  final List<AssignedUser> assignedUsers;
  final String? id;
  final bool? isActive;
  final String? exclusiveType;
  final List<dynamic>? defaultList;

  Map<String, dynamic> toJson() => {
    'timeBasedPricing': timeBasedPricing,
    'category': category,
    'description': description,
    'price': price,
    'seatType': seatType,
    'totalTickets': totalTickets,
    'isFree': isFree,
    'ticketCategory': ticketCategory,
    'isRedeemable': isRedeemable,
    'redeemableAmount': redeemableAmount,
    'isExclusive': isExclusive,
    'assignedUsers': assignedUsers.map((user) => user.toJson()).toList(),
    '_id': id,
    'isActive': isActive,
    'exclusiveType': exclusiveType,
    'default': defaultList,
  };
}

class AssignedUser {
  AssignedUser({
    required this.email,
    required this.name,
    required this.phone,
    required this.userLimit,
    required this.isActive,
    required this.id,
  });

  factory AssignedUser.fromJson(Map<String, dynamic> json) => AssignedUser(
    email: json['email'] ?? '',
    name: json['name'] ?? '',
    phone: json['phone'] ?? '',
    userLimit: json['userLimit'] ?? 0,
    isActive: json['isActive'] ?? false,
    id: json['_id'] ?? json['id'] ?? '',
  );
  final String email;
  final String name;
  final String phone;
  final int userLimit;
  final bool isActive;
  final String id;

  Map<String, dynamic> toJson() => {
    'email': email,
    'name': name,
    'phone': phone,
    'userLimit': userLimit,
    'isActive': isActive,
    '_id': id,
  };
}

class SeatArrangementResponse {
  SeatArrangementResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory SeatArrangementResponse.fromJson(Map<String, dynamic> json) =>
      SeatArrangementResponse(
        status: json['status'] ?? '',
        message: json['message'] ?? '',
        data: SeatArrangementData.fromJson(json['data']),
      );
  final String status;
  final String message;
  final SeatArrangementData data;

  Map<String, dynamic> toJson() => {
    'status': status,
    'message': message,
    'data': data.toJson(),
  };
}

class SeatArrangementData {
  SeatArrangementData({
    required this.eventId,
    required this.eventTitle,
    required this.seatArrangements,
  });

  factory SeatArrangementData.fromJson(Map<String, dynamic> json) =>
      SeatArrangementData(
        eventId: json['eventId'] ?? '',
        eventTitle: json['eventTitle'] ?? '',
        seatArrangements: (json['seatArrangements'] as List<dynamic>)
            .map((arrangement) => SeatArrangementModel.fromJson(arrangement))
            .toList(),
      );
  final String eventId;
  final String eventTitle;
  final List<SeatArrangementModel> seatArrangements;

  Map<String, dynamic> toJson() => {
    'eventId': eventId,
    'eventTitle': eventTitle,
    'seatArrangements': seatArrangements.map((arr) => arr.toJson()).toList(),
  };
}
