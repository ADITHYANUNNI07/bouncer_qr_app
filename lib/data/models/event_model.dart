class EventModel {
  final String id;
  final String title;
  final String overview;
  final DateTime eventDate;
  final int eventDuration;
  final String venue;
  final String? venueImage;
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final List<String> languages;
  final List<String> eventTypes;
  final List<String> entryAllowedFor;
  final List<String> prohibitedItems;
  final int totalTickets;
  final List<Artist> artists;
  final List<String> images;
  final List<SeatArrangement> seatArrangements;
  final bool isActive;
  final String termsAndConditions;
  final bool safeForKids;
  final bool safeForPets;
  final bool allAges;
  final bool wheelchairAccessible;
  final String? ticketNeedFor;
  final List<FAQ> faqs;
  final Statistics statistics;

  EventModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.eventDate,
    required this.eventDuration,
    required this.venue,
    this.venueImage,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.languages,
    required this.eventTypes,
    required this.entryAllowedFor,
    required this.prohibitedItems,
    required this.totalTickets,
    required this.artists,
    required this.images,
    required this.seatArrangements,
    required this.isActive,
    required this.termsAndConditions,
    required this.safeForKids,
    required this.safeForPets,
    required this.allAges,
    required this.wheelchairAccessible,
    this.ticketNeedFor,
    required this.faqs,
    required this.statistics,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
    id: json['id'] as String,
    title: json['title'] as String,
    overview: json['overview'] as String,
    eventDate: DateTime.parse(json['eventDate'] as String),
    eventDuration: json['eventDuration'] as int,
    venue: json['venue'] as String,
    venueImage: json['venueImage'] as String?,
    latitude: json['latitude'] as double,
    longitude: json['longitude'] as double,
    address: json['address'] as String,
    city: json['city'] as String,
    languages: List<String>.from(json['languages'] as List),
    eventTypes: List<String>.from(json['eventTypes'] as List),
    entryAllowedFor: List<String>.from(json['entryAllowedFor'] as List),
    prohibitedItems: List<String>.from(json['prohibitedItems'] as List),
    totalTickets: json['totalTickets'] as int,
    artists: (json['artists'] as List)
        .map((e) => Artist.fromJson(e as Map<String, dynamic>))
        .toList(),
    images: List<String>.from(json['images'] as List),
    seatArrangements: (json['seatArrangements'] as List)
        .map((e) => SeatArrangement.fromJson(e as Map<String, dynamic>))
        .toList(),
    isActive: json['isActive'] as bool,
    termsAndConditions: json['termsAndConditions'] as String,
    safeForKids: json['safeForKids'] as bool,
    safeForPets: json['safeForPets'] as bool,
    allAges: json['allAges'] as bool,
    wheelchairAccessible: json['wheelchairAccessible'] as bool,
    ticketNeedFor: json['ticketNeedFor'] as String?,
    faqs: (json['faqs'] as List)
        .map((e) => FAQ.fromJson(e as Map<String, dynamic>))
        .toList(),
    statistics: Statistics.fromJson(json['statistics'] as Map<String, dynamic>),
  );

  double get minTicketPrice {
    if (seatArrangements.isEmpty) return 0;
    return seatArrangements
        .where((seat) => !seat.isFree)
        .map((seat) => seat.price)
        .reduce((a, b) => a < b ? a : b);
  }

  String? get posterImage => images.isNotEmpty ? images.first : null;
}

class Artist {
  final String name;
  final String designation;
  final String description;
  final String? instagram;
  final String? facebook;
  final String? twitter;
  final List<String> imagesUrl;
  final List<String> videosUrl;
  final List<String> audiosUrl;

  Artist({
    required this.name,
    required this.designation,
    required this.description,
    this.instagram,
    this.facebook,
    this.twitter,
    required this.imagesUrl,
    required this.videosUrl,
    required this.audiosUrl,
  });

  factory Artist.fromJson(Map<String, dynamic> json) => Artist(
    name: json['name'] as String,
    designation: json['designation'] as String,
    description: json['description'] as String,
    instagram: json['instagram'] as String?,
    facebook: json['facebook'] as String?,
    twitter: json['twitter'] as String?,
    imagesUrl: List<String>.from(json['imagesUrl'] as List),
    videosUrl: List<String>.from(json['videosUrl'] as List),
    audiosUrl: List<String>.from(json['audiosUrl'] as List),
  );
}

class SeatArrangement {
  final String category;
  final double price;
  final String seatType;
  final int totalTickets;
  final bool isFree;
  final String? ticketCategory;
  final TimeBasedPricing? timeBasedPricing;
  final bool isRedeemable;
  final double redeemableAmount;

  SeatArrangement({
    required this.category,
    required this.price,
    required this.seatType,
    required this.totalTickets,
    required this.isFree,
    this.ticketCategory,
    this.timeBasedPricing,
    required this.isRedeemable,
    required this.redeemableAmount,
  });

  factory SeatArrangement.fromJson(Map<String, dynamic> json) =>
      SeatArrangement(
        category: json['category'] as String,
        price: (json['price'] as num).toDouble(),
        seatType: json['seatType'] as String,
        totalTickets: json['totalTickets'] as int,
        isFree: json['isFree'] as bool? ?? false,
        ticketCategory: json['ticketCategory'] as String?,
        timeBasedPricing: json['timeBasedPricing'] != null
            ? TimeBasedPricing.fromJson(
                json['timeBasedPricing'] as Map<String, dynamic>,
              )
            : null,
        isRedeemable: json['isRedeemable'] as bool? ?? false,
        redeemableAmount: (json['redeemableAmount'] as num?)?.toDouble() ?? 0,
      );
}

class TimeBasedPricing {
  final bool isEnabled;
  final PricingTime before9PM;
  final PricingTime after9PM;

  TimeBasedPricing({
    required this.isEnabled,
    required this.before9PM,
    required this.after9PM,
  });

  factory TimeBasedPricing.fromJson(
    Map<String, dynamic> json,
  ) => TimeBasedPricing(
    isEnabled: json['isEnabled'] as bool,
    before9PM: PricingTime.fromJson(json['before9PM'] as Map<String, dynamic>),
    after9PM: PricingTime.fromJson(json['after9PM'] as Map<String, dynamic>),
  );
}

class PricingTime {
  final double price;
  final bool isFree;

  PricingTime({required this.price, required this.isFree});

  factory PricingTime.fromJson(Map<String, dynamic> json) => PricingTime(
    price: (json['price'] as num).toDouble(),
    isFree: json['isFree'] as bool,
  );
}

class FAQ {
  final String question;
  final String answer;

  FAQ({required this.question, required this.answer});

  factory FAQ.fromJson(Map<String, dynamic> json) => FAQ(
    question: json['question'] as String,
    answer: json['answer'] as String,
  );
}

class Statistics {
  final int totalTicketsSold;
  final double totalRevenue;
  final bool isLive;

  Statistics({
    required this.totalTicketsSold,
    required this.totalRevenue,
    required this.isLive,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) => Statistics(
    totalTicketsSold: json['totalTicketsSold'] as int,
    totalRevenue: (json['totalRevenue'] as num).toDouble(),
    isLive: json['isLive'] as bool,
  );
}
