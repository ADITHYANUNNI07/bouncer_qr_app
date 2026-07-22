import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bouncer_qr_app/data/models/bouncer_event_stats.dart';
import 'package:bouncer_qr_app/data/models/entry_response.dart';
import 'package:bouncer_qr_app/data/models/event_model.dart';
import 'package:bouncer_qr_app/data/models/event_statistics_model.dart';
import 'package:bouncer_qr_app/data/models/offline_booking_response.dart';
import 'package:bouncer_qr_app/data/models/scan_ticket_response.dart';
import 'package:bouncer_qr_app/data/models/seat_arrangement_model.dart';
import 'package:bouncer_qr_app/data/network/api_wrapper.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/res/navigators/routes_path.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class EventProvider extends ChangeNotifier {
  final ApiWrapper _api;
  final SessionManager _sessionManager;

  EventProvider(this._api, this._sessionManager);

  bool _isLoading = false;
  bool _hasError = false;
  bool _hasReachedMax = false;
  List<EventModel> _events = [];
  int _currentPage = 1;
  int _totalPages = 1;

  // Bouncer stats cache
  BouncerEventStatsData? _bouncerStats;
  bool _isLoadingBouncerStats = false;

  // Seat arrangements cache
  SeatArrangementData? _seatArrangements;
  bool _isLoadingSeatArrangements = false;

  // Seat selection state
  int? _selectedTicketIndex;
  int _ticketCount = 1;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  bool get hasReachedMax => _hasReachedMax;
  List<EventModel> get events => _events;

  // Bouncer stats getters
  BouncerEventStatsData? get bouncerStats => _bouncerStats;
  bool get isLoadingBouncerStats => _isLoadingBouncerStats;

  // Seat arrangements getters
  SeatArrangementData? get seatArrangements => _seatArrangements;
  bool get isLoadingSeatArrangements => _isLoadingSeatArrangements;

  // Seat selection getters
  int? get selectedTicketIndex => _selectedTicketIndex;
  int get ticketCount => _ticketCount;

  Future<void> fetchEvents({bool isLoadMore = false}) async {
    if (_isLoading || (_hasReachedMax && isLoadMore)) return;

    _isLoading = true;
    if (!isLoadMore) {
      _events = [];
      _currentPage = 1;
      _hasReachedMax = false;
    }
    notifyListeners();

    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/admin/events',
        ApiRequestType.get,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        queryParameters: {
          'page': _currentPage.toString(),
          'limit': '10',
          'status': 'all',
          'search': '',
        },
      );

      if (!response.hasError) {
        final data = jsonDecode(response.data);
        final List<dynamic> eventList = data['data']['events'] as List;
        final pagination = data['data']['pagination'] as Map<String, dynamic>;

        final events = eventList.map(
          (e) => EventModel.fromJson(e as Map<String, dynamic>),
        );

        if (_currentPage == 1) {
          _events = events.toList();
        } else {
          _events.addAll(events);
        }

        _totalPages = pagination['totalPages'] as int;
        _hasReachedMax = !pagination['hasNextPage'];
        _hasError = false;
      } else {
        _hasError = true;
      }
    } catch (e) {
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (!_hasReachedMax) {
      _currentPage++;
      await fetchEvents(isLoadMore: true);
    }
  }

  void searchEvents(String query) {
    if (query.isEmpty) {
      fetchEvents();
    } else {
      _events = _events
          .where(
            (event) =>
                event.title.toLowerCase().contains(query.toLowerCase()) ||
                event.overview.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      notifyListeners();
    }
  }

  Future<EventStatisticsModel?> fetchEventStatistics(String eventId) async {
    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/admin/events/$eventId/statistics',
        ApiRequestType.get,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!response.hasError) {
        final data = jsonDecode(response.data);
        return EventStatisticsModel.fromJson(
          data['data'] as Map<String, dynamic>,
        );
      }
    } catch (e) {
      AppLog.error('Failed to fetch event statistics: $e');
    }
    return null;
  }

  Future<BouncerEventStatsData?> fetchBouncerEventStats({
    bool forceRefresh = false,
    BuildContext? context,
  }) async {
    // Return cached data if available and not forcing refresh
    if (!forceRefresh && _bouncerStats != null && !_isLoadingBouncerStats) {
      return _bouncerStats;
    }

    if (_isLoadingBouncerStats) return _bouncerStats;

    _isLoadingBouncerStats = true;
    notifyListeners();

    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/bouncer/event-stats',
        ApiRequestType.get,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!response.hasError) {
        final data = jsonDecode(response.data);
        _bouncerStats = BouncerEventStatsData.fromJson(
          data['data'] as Map<String, dynamic>,
        );
      } else {
        // Check for authentication failure
        try {
          final errorData = jsonDecode(response.data);
          final status = errorData['status'] as String? ?? '';
          final message = errorData['message'] as String? ?? '';

          if ((response.statusCode == 500 || response.statusCode == 401) &&
              (message.toLowerCase().contains('authentication failed') ||
                  message.toLowerCase().contains('authentication') ||
                  status.toLowerCase() == 'error')) {
            // Clear session and navigate to login
            await _sessionManager.clearSession();
            if (context != null && context.mounted) {
              // Use go_router to navigate to login
              // ignore: use_build_context_synchronously
              context.go(RoutesPath.loginScreen);
            }
          }
        } catch (e) {
          AppLog.error('Failed to parse error response: $e');
        }
        _bouncerStats = null;
      }
    } catch (e) {
      AppLog.error('Failed to fetch bouncer event stats: $e');
      _bouncerStats = null;
    } finally {
      _isLoadingBouncerStats = false;
      notifyListeners();
    }

    return _bouncerStats;
  }

  Future<SeatArrangementData?> fetchSeatArrangements({
    bool forceRefresh = false,
  }) async {
    // Return cached data if available and not forcing refresh
    if (!forceRefresh &&
        _seatArrangements != null &&
        !_isLoadingSeatArrangements) {
      return _seatArrangements;
    }

    if (_isLoadingSeatArrangements) return _seatArrangements;

    _isLoadingSeatArrangements = true;
    notifyListeners();

    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/bouncer/events/${_bouncerStats?.eventId}/seat-arrangements',
        ApiRequestType.get,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (!response.hasError) {
        final data = jsonDecode(response.data);
        _seatArrangements = SeatArrangementData.fromJson(
          data['data'] as Map<String, dynamic>,
        );
      } else {
        _seatArrangements = null;
      }
    } catch (e) {
      AppLog.error('Failed to fetch seat arrangements: $e');
      _seatArrangements = null;
    } finally {
      _isLoadingSeatArrangements = false;
      notifyListeners();
    }

    return _seatArrangements;
  }

  // Seat selection methods
  void selectTicket(int ticketIndex) {
    _selectedTicketIndex = ticketIndex;
    _ticketCount = 1;
    notifyListeners();
  }

  void updateTicketCount(int count) {
    if (count >= 1) {
      _ticketCount = count;
      notifyListeners();
    }
  }

  void resetSeatSelection() {
    _selectedTicketIndex = null;
    _ticketCount = 1;
    notifyListeners();
  }

  Future<ScanTicketResponse> scanTicket(String ticketId) async {
    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/bouncer/scan-ticket/$ticketId',
        ApiRequestType.get,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.data);
      return ScanTicketResponse.fromJson(data);
    } catch (e) {
      AppLog.error('Failed to scan ticket: $e');
      return ScanTicketResponse(
        status: 'error',
        message: 'Failed to scan ticket: $e',
      );
    }
  }

  Future<EntryResponse> markPartialEntry(
    String ticketId,
    int entryCount,
  ) async {
    try {
      final token = await _sessionManager.accessToken();

      AppLog.info(
        'Making partial entry request for ticket: $ticketId, count: $entryCount',
      );

      final requestData = {'ticketId': ticketId, 'entryCount': entryCount};
      AppLog.info('Request data: $requestData');

      final response = await _api.makeRequest(
        '/api/bouncer/entry-partial',
        ApiRequestType.post,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        data: requestData,
      );

      AppLog.info('Partial entry response: ${response.statusCode}');
      AppLog.info('Response body: ${response.data}');

      if (response.hasError) {
        AppLog.error('API returned error: ${response.data}');
        return EntryResponse(
          status: 'error',
          message: response.data.contains('error')
              ? jsonDecode(response.data)['error']
              : 'Server error occurred',
        );
      }

      final data = jsonDecode(response.data);
      return EntryResponse.fromJson(data);
    } catch (e) {
      AppLog.error('Failed to mark partial entry: $e');
      return EntryResponse(
        status: 'error',
        message: 'Failed to mark partial entry: $e',
      );
    }
  }

  Future<EntryResponse> markFullEntry(String ticketId) async {
    try {
      final token = await _sessionManager.accessToken();

      AppLog.info('Making full entry request for ticket: $ticketId');
      AppLog.info('Token: ${token?.substring(0, 20)}...');

      final requestData = {'ticketId': ticketId};
      AppLog.info('Request data: $requestData');

      final response = await _api.makeRequest(
        '/api/bouncer/entry-full',
        ApiRequestType.post,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        data: requestData,
      );

      AppLog.info('Response received: ${response.statusCode}');
      AppLog.info('Response body: ${response.data}');

      if (response.hasError) {
        AppLog.error('API returned error: ${response.data}');
        return EntryResponse(
          status: 'error',
          message: response.data.contains('error')
              ? jsonDecode(response.data)['error']
              : 'Server error occurred',
        );
      }

      final data = jsonDecode(response.data);
      return EntryResponse.fromJson(data);
    } catch (e) {
      AppLog.error('Failed to mark full entry: $e');
      return EntryResponse(
        status: 'error',
        message: 'Failed to mark full entry: $e',
      );
    }
  }

  Future<EntryResponse> markEntryByCategory(
    String sessionId,
    List<Map<String, dynamic>> entries,
  ) async {
    try {
      final token = await _sessionManager.accessToken();

      AppLog.info('Making entry-by-category request for session: $sessionId');
      AppLog.info('Entries: $entries');

      final requestData = {'sessionId': sessionId, 'entries': entries};
      AppLog.info('Request data: $requestData');

      final response = await _api.makeRequest(
        '/api/bouncer/entry-by-category',
        ApiRequestType.post,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        data: requestData,
      );

      AppLog.info('Entry-by-category response: ${response.statusCode}');
      AppLog.info('Response body: ${response.data}');

      if (response.hasError) {
        AppLog.error('API returned error: ${response.data}');
        return EntryResponse(
          status: 'error',
          message: response.data.contains('error')
              ? jsonDecode(response.data)['error']
              : 'Server error occurred',
        );
      }

      final data = jsonDecode(response.data);
      return EntryResponse.fromJson(data);
    } catch (e) {
      AppLog.error('Failed to mark entry by category: $e');
      return EntryResponse(
        status: 'error',
        message: 'Failed to mark entry by category: $e',
      );
    }
  }

  Future<OfflineBookingResponse?> createOfflineBooking({
    required String seatCategory,
    required int quantity,
    required String userName,
    required String userPhone,
    required String userEmail,
    required String paymentMethod,
    required String notes,
  }) async {
    try {
      final token = await _sessionManager.accessToken();
      final response = await _api.makeRequest(
        '/api/bouncer/offline-booking',
        ApiRequestType.post,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        data: {
          'seatCategory': seatCategory,
          'quantity': quantity,
          'userName': userName,
          'userPhone': userPhone,
          'userEmail': userEmail,
          'paymentMethod': paymentMethod,
          'notes': notes,
        },
        showLoader: true,
      );

      if (!response.hasError) {
        final data = jsonDecode(response.data);
        return OfflineBookingResponse.fromJson(data);
      } else {
        AppLog.error('Failed to create offline booking: ${response.data}');
        return null;
      }
    } catch (e) {
      AppLog.error('Failed to create offline booking: $e');
      return null;
    }
  }
}
