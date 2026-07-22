import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:bouncer_qr_app/data/data.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

class ApiWrapper {
  ApiWrapper(this.baseUrl);
  final String baseUrl;
  final SessionManager _sessionManager = SessionManager.instance;
  static bool _isRefreshing = false;
  static Completer<String>? _refreshCompleter;
  static bool _isHandlingUnauthorized = false;

  static const int _timeoutDuration = 120;
  static const int _tokenRefreshRetryLimit = 3;

  Future<ResponseModel> _handleNoInternet() async {
    await Utility.showErrorDialog(TranslatedStrings.noInternet);
    return const ResponseModel(
      data: TranslatedStrings.noInternet,
      statusCode: 1000,
      hasError: true,
    );
  }

  Future<String> _refreshToken() async {
    if (_isRefreshing) return await _refreshCompleter!.future;

    _isRefreshing = true;
    _refreshCompleter = Completer<String>();

    try {
      final newToken = await refreshToken();
      _refreshCompleter!.complete(newToken);
      return newToken;
    } catch (e, st) {
      AppLog.error('Token refresh failed', st);
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _isRefreshing = false;
      _refreshCompleter = null;
    }
  }

  /// calls api to refresh the token
  Future<String> refreshToken() async {
    await _sessionManager.clearSession();
    return '';
    // final _refreshTokenService =
    //     InjectionUtils.getOtherClass<RefreshTokenService>();
    // return await _refreshTokenService.refreshAuthToken(isLoading: false);
  }

  // Future<void> _handleUnauthorized() async {
  //   await InjectionUtils.getOtherClass<SessionManager>().clearSession();
  //   await InjectionUtils.getUseCase<GetGuestTokenUseCase>()
  //       .executeGetGuestToken(showLoader: false);
  //   RouteManagement.goToLogin();
  // }
  Future<void> _handleUnauthorized() async {
    var city = await _sessionManager.city();
    var country = await _sessionManager.getCountry();
    var lat = await _sessionManager.getLat();
    var lng = await _sessionManager.getlng();
    var state = await _sessionManager.getState();
    await _sessionManager.clearSession();
    _sessionManager
      ..savecity(city)
      ..saveState(state)
      ..saveCountry(country)
      ..savelat(lat)
      ..savelng(lng);
  }

  Map<String, String> _updateHeadersWithToken(
    Map<String, String>? headers,
    String newToken,
  ) {
    final updatedHeaders = Map<String, String>.from(headers ?? {});
    if (updatedHeaders.containsKey('Authorization')) {
      updatedHeaders['Authorization'] = newToken;
    }
    if (updatedHeaders.containsKey('authorization')) {
      updatedHeaders['authorization'] = newToken;
    }
    return updatedHeaders;
  }

  Future<ResponseModel> makeRequest(
    String apiUrl,
    ApiRequestType requestType, {
    dynamic data,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    bool showLoader = false,
    bool isThirdParty = false,
    int retryCount = 0,
  }) async {
    if (await Utility.isNetworkAvailable) {
      return _handleNoInternet();
    }

    try {
      var response = await _makeRequest(
        apiUrl,
        requestType,
        data: data,
        headers: headers?..removeEmptyValues(),
        queryParameters: queryParameters,
        showLoader: showLoader,
        isThirdParty: isThirdParty,
      );
      // if (response.statusCode == 500) {
      //   await Utility.showErrorDialog(response.data);
      // }
      if (response.statusCode == 401) {
        if (!_isHandlingUnauthorized) {
          _isHandlingUnauthorized = true;
          await _handleUnauthorized();
          _isHandlingUnauthorized = false;
        }
        return response;
      }

      if (response.statusCode == 406 && retryCount < _tokenRefreshRetryLimit) {
        try {
          final newToken = await _refreshToken();
          final updatedHeaders = _updateHeadersWithToken(headers, newToken);

          return makeRequest(
            apiUrl,
            requestType,
            data: data,
            headers: updatedHeaders,
            queryParameters: queryParameters,
            showLoader: showLoader,
            isThirdParty: isThirdParty,
            retryCount: retryCount + 1,
          );
        } catch (e) {
          AppLog.error('Token refresh failed after retry');
          return response;
        }
      }

      return response;
    } catch (e, st) {
      AppLog.error(e.toString());
      AppLog.error('Request failed:  $apiUrl', st);
      return const ResponseModel(
        data: '{"message":"Something went wrong"}',
        hasError: true,
        statusCode: 500,
      );
    }
  }

  Future<ResponseModel> _makeRequest(
    String apiUrl,
    ApiRequestType requestType, {
    dynamic data,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    bool showLoader = false,
    bool isThirdParty = false,
  }) async {
    final uri = Uri.parse(
      isThirdParty ? apiUrl : baseUrl + apiUrl,
    ).replace(queryParameters: queryParameters);

    if (showLoader) Utility.showLoader();

    try {
      print('Making request to: $uri');
      print('Request type: $requestType');
      print('Headers: $headers');
      print('Query parameters: $queryParameters');

      final response =
          await _executeRequest(
            uri,
            requestType,
            headers: headers,
            data: data,
          ).timeout(
            const Duration(seconds: _timeoutDuration),
            onTimeout: () {
              print('Request timed out after $_timeoutDuration seconds');
              throw TimeoutException(
                'Request timed out after $_timeoutDuration seconds',
              );
            },
          );

      if (showLoader) Utility.closeLoader();

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      final res = _processResponse(
        response,
        apiUrl,
        requestType,
        data,
        headers,
      );
      return res;
    } on TimeoutException catch (e) {
      print('Timeout error: $e');
      if (showLoader) Utility.closeLoader();
      return ResponseModel(
        data: '{"message":"Request timed out"}',
        statusCode: 408,
        hasError: true,
      );
    } catch (e, st) {
      print('Request error: $e');
      print('Stack trace: $st');
      if (showLoader) Utility.closeLoader();
      return ResponseModel(
        data: '{"message":"$e"}',
        statusCode: 500,
        hasError: true,
      );
    }
  }

  Future<http.Response> _executeRequest(
    Uri uri,
    ApiRequestType requestType, {
    Map<String, String>? headers,
    dynamic data,
  }) async {
    final options = const Duration(seconds: _timeoutDuration);
    final jsonData = data != null ? jsonEncode(data) : null;

    switch (requestType) {
      case ApiRequestType.get:
        return http.get(uri, headers: headers).timeout(options);
      case ApiRequestType.post:
        return http
            .post(uri, headers: headers, body: jsonData)
            .timeout(options);
      case ApiRequestType.put:
        return http.put(uri, headers: headers, body: jsonData).timeout(options);
      case ApiRequestType.patch:
        return http
            .patch(uri, headers: headers, body: jsonData)
            .timeout(options);
      case ApiRequestType.delete:
        return http
            .delete(uri, headers: headers, body: jsonData)
            .timeout(options);
    }
  }

  ResponseModel _processResponse(
    http.Response response,
    String apiUrl,
    ApiRequestType requestType,
    dynamic data,
    Map<String, String>? headers,
  ) {
    AppLog.info('''
      Response Details:
      Method: ${response.request?.method}
      Status: ${response.statusCode}
      URL: ${response.request?.url}
      Request Data: $data
      headers: $headers
      Response: ${response.body}
    ''');

    return ResponseModel(
      data: response.body,
      hasError: !_isSuccessStatusCode(response.statusCode),
      statusCode: response.statusCode,
    );
  }

  bool _isSuccessStatusCode(int statusCode) =>
      statusCode >= 200 && statusCode < 300;

  // ResponseModel _proceedWithErrorResponse(
  //     ResponseModel res, http.Response response) {
  //   final message = Utility.getErrorMessage(res);
  //   throw ApiError(message, statusCode: res.statusCode);
  // }
}
