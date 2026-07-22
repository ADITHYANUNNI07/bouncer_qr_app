class BouncerEventStatsResponse {
  final String status;
  final String message;
  final BouncerEventStatsData data;

  BouncerEventStatsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory BouncerEventStatsResponse.fromJson(Map<String, dynamic> json) =>
      BouncerEventStatsResponse(
        status: json['status'] as String,
        message: json['message'] as String,
        data: BouncerEventStatsData.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
      );
}

class BouncerEventStatsData {
  final String eventTitle;
  final String eventId;
  final String venue;
  final DateTime eventDate;
  final String eventStatus;
  final BouncerStatistics statistics;
  final DateTime generatedAt;

  BouncerEventStatsData({
    required this.eventTitle,
    required this.venue,
    required this.eventDate,
    required this.eventStatus,
    required this.statistics,
    required this.generatedAt,
    required this.eventId,
  });

  factory BouncerEventStatsData.fromJson(Map<String, dynamic> json) =>
      BouncerEventStatsData(
        eventTitle: json['eventTitle'] as String,
        eventId: json['eventId'] as String? ?? '68c05bbcd69fd789b82d3f2d',
        venue: json['venue'] as String,
        eventDate: DateTime.parse(json['eventDate'] as String),
        eventStatus: json['eventStatus'] as String,
        statistics: BouncerStatistics.fromJson(
          json['statistics'] as Map<String, dynamic>,
        ),
        generatedAt: DateTime.parse(json['generatedAt'] as String),
      );
}

class BouncerStatistics {
  final int totalTicketsSold;
  final double totalRevenue;
  final int totalAttended;
  final int remainingTickets;
  final String attendanceRate;

  BouncerStatistics({
    required this.totalTicketsSold,
    required this.totalRevenue,
    required this.totalAttended,
    required this.remainingTickets,
    required this.attendanceRate,
  });

  factory BouncerStatistics.fromJson(Map<String, dynamic> json) =>
      BouncerStatistics(
        totalTicketsSold: json['totalTicketsSold'] as int? ?? 0,
        totalRevenue: (json['totalRevenue'] as num? ?? 0).toDouble(),
        totalAttended: json['totalAttended'] as int? ?? 0,
        remainingTickets: json['remainingTickets'] as int? ?? 0,
        attendanceRate: json['attendanceRate'] is int?
            ? json['attendanceRate'].toString()
            : json['attendanceRate'] as String? ?? '',
      );
}
