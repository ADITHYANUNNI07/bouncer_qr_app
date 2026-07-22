class EntryResponse {
  final String status;
  final String message;
  final EntryData? data;

  EntryResponse({required this.status, required this.message, this.data});

  factory EntryResponse.fromJson(Map<String, dynamic> json) => EntryResponse(
    status: json['status'] as String? ?? '',
    message: json['message'] as String? ?? json['error'] as String? ?? '',
    data: json['data'] != null
        ? EntryData.fromJson(json['data'] as Map<String, dynamic>? ?? {})
        : null,
  );

  bool get isSuccess => status == 'success';
}

class EntryData {
  final String sessionId;
  final int totalPeople;
  final int enteredPeople;
  final int remainingPeople;
  final String entryStatus;
  final DateTime enteredAt;
  final String enteredBy;
  final List<SessionTicket> sessionTickets;

  EntryData({
    required this.sessionId,
    required this.totalPeople,
    required this.enteredPeople,
    required this.remainingPeople,
    required this.entryStatus,
    required this.enteredAt,
    required this.enteredBy,
    required this.sessionTickets,
  });

  factory EntryData.fromJson(Map<String, dynamic> json) => EntryData(
    sessionId: json['sessionId'] as String? ?? '',
    totalPeople: json['totalPeople'] as int? ?? 0,
    enteredPeople: json['enteredPeople'] as int? ?? 0,
    remainingPeople: json['remainingPeople'] as int? ?? 0,
    entryStatus: json['entryStatus'] as String? ?? '',
    enteredAt: json['enteredAt'] != null
        ? DateTime.parse(json['enteredAt'] as String)
        : DateTime.now(),
    enteredBy: json['enteredBy'] as String? ?? '',
    sessionTickets: (json['sessionTickets'] as List? ?? [])
        .map((e) => SessionTicket.fromJson(e as Map<String, dynamic>? ?? {}))
        .toList(),
  );

  bool get isCompleted => entryStatus == 'COMPLETED';
}

class SessionTicket {
  final String ticketId;
  final String seatCategory;
  final int peopleAllowed;
  final int peopleEntered;
  final String entryStatus;

  SessionTicket({
    required this.ticketId,
    required this.seatCategory,
    required this.peopleAllowed,
    required this.peopleEntered,
    required this.entryStatus,
  });

  factory SessionTicket.fromJson(Map<String, dynamic> json) => SessionTicket(
    ticketId: json['ticketId'] as String? ?? '',
    seatCategory: json['seatCategory'] as String? ?? '',
    peopleAllowed: json['peopleAllowed'] as int? ?? 0,
    peopleEntered: json['peopleEntered'] as int? ?? 0,
    entryStatus: json['entryStatus'] as String? ?? '',
  );

  bool get isCompleted => entryStatus == 'COMPLETED';
}
