class LoginResponse {
  LoginResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    status: json['status'] as String,
    message: json['message'] as String,
    data: LoginData.fromJson(json['data'] as Map<String, dynamic>),
  );
  final String status;
  final String message;
  final LoginData data;
}

class LoginData {
  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    bouncer: Bouncer.fromJson(json['bouncer'] as Map<String, dynamic>),
    tokens: Tokens.fromJson(json['tokens'] as Map<String, dynamic>),
  );

  LoginData({required this.bouncer, required this.tokens});
  final Bouncer bouncer;
  final Tokens tokens;
}

class Bouncer {
  Bouncer({
    required this.id,
    required this.bouncerId,
    required this.username,
    required this.eventId,
    required this.eventTitle,
    required this.venue,
    required this.permissions,
    required this.isActive,
    required this.createdBy,
    required this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Bouncer.fromJson(Map<String, dynamic> json) => Bouncer(
    id: json['id'] as String,
    bouncerId: json['bouncerId'] as String,
    username: json['username'] as String,
    eventId: json['eventId'] as String,
    eventTitle: json['eventTitle'] as String,
    venue: json['venue'] as String,
    permissions: Permissions.fromJson(
      json['permissions'] as Map<String, dynamic>,
    ),
    isActive: json['isActive'] as bool,
    createdBy: json['createdBy'] as String,
    lastLoginAt: DateTime.parse(json['lastLoginAt'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  final String id;
  final String bouncerId;
  final String username;
  final String eventId;
  final String eventTitle;
  final String venue;
  final Permissions permissions;
  final bool isActive;
  final String createdBy;
  final DateTime lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class Permissions {
  Permissions({
    required this.scanTickets,
    required this.markEntry,
    required this.createOfflineBookings,
    required this.viewStats,
  });

  factory Permissions.fromJson(Map<String, dynamic> json) => Permissions(
    scanTickets: json['scanTickets'] as bool,
    markEntry: json['markEntry'] as bool,
    createOfflineBookings: json['createOfflineBookings'] as bool,
    viewStats: json['viewStats'] as bool,
  );

  final bool scanTickets;
  final bool markEntry;
  final bool createOfflineBookings;
  final bool viewStats;
}

class Tokens {
  Tokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.expiresIn,
  });

  factory Tokens.fromJson(Map<String, dynamic> json) => Tokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    expiresAt: json['expiresAt'] as int,
    expiresIn: json['expiresIn'] as String,
  );
  final String accessToken;
  final String refreshToken;
  final int expiresAt;
  final String expiresIn;
}
