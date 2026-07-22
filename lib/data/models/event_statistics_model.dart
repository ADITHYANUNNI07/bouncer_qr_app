class EventStatisticsModel {
  final String title;
  final DateTime eventDate;
  final int totalTicketsAvailable;
  final int totalTicketsSold;
  final double totalRevenue;
  final double occupancyRate;
  final List<SeatTypeBreakdown> seatTypeBreakdown;
  final StatisticsSummary summary;

  EventStatisticsModel({
    required this.title,
    required this.eventDate,
    required this.totalTicketsAvailable,
    required this.totalTicketsSold,
    required this.totalRevenue,
    required this.occupancyRate,
    required this.seatTypeBreakdown,
    required this.summary,
  });

  factory EventStatisticsModel.fromJson(Map<String, dynamic> json) =>
      EventStatisticsModel(
        title: json['title'] as String,
        eventDate: DateTime.parse(json['eventDate'] as String),
        totalTicketsAvailable: json['totalTicketsAvailable'] as int,
        totalTicketsSold: json['totalTicketsSold'] as int,
        totalRevenue: (json['totalRevenue'] as num).toDouble(),
        occupancyRate: (json['occupancyRate'] as num).toDouble(),
        seatTypeBreakdown: (json['seatTypeBreakdown'] as List)
            .map((e) => SeatTypeBreakdown.fromJson(e as Map<String, dynamic>))
            .toList(),
        summary: StatisticsSummary.fromJson(
          json['summary'] as Map<String, dynamic>,
        ),
      );
}

class SeatTypeBreakdown {
  final String category;
  final double price;
  final int totalTickets;
  final int ticketsSold;
  final double revenue;
  final bool isFree;
  final bool isRedeemable;
  final double redeemableAmount;

  SeatTypeBreakdown({
    required this.category,
    required this.price,
    required this.totalTickets,
    required this.ticketsSold,
    required this.revenue,
    required this.isFree,
    required this.isRedeemable,
    required this.redeemableAmount,
  });

  factory SeatTypeBreakdown.fromJson(Map<String, dynamic> json) =>
      SeatTypeBreakdown(
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        totalTickets: json['totalTickets'] as int,
        ticketsSold: json['ticketsSold'] as int,
        revenue: (json['revenue'] as num).toDouble(),
        isFree: json['isFree'] as bool,
        isRedeemable: json['isRedeemable'] as bool,
        redeemableAmount: (json['redeemableAmount'] as num).toDouble(),
      );
}

class StatisticsSummary {
  final int freeTicketsSold;
  final int paidTicketsSold;
  final String highestRevenueCategory;
  final String lowestRevenueCategory;

  StatisticsSummary({
    required this.freeTicketsSold,
    required this.paidTicketsSold,
    required this.highestRevenueCategory,
    required this.lowestRevenueCategory,
  });

  factory StatisticsSummary.fromJson(Map<String, dynamic> json) =>
      StatisticsSummary(
        freeTicketsSold: json['freeTicketsSold'] as int,
        paidTicketsSold: json['paidTicketsSold'] as int,
        highestRevenueCategory: json['highestRevenueCategory'] as String,
        lowestRevenueCategory: json['lowestRevenueCategory'] as String,
      );
}
