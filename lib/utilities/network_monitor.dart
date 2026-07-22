import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/main.dart';
import 'package:bouncer_qr_app/presentation/presentation.dart';
import 'package:bouncer_qr_app/res/res.dart';

/// Network connectivity monitor that automatically checks network status
/// and shows appropriate UI feedback across the entire app
bool isToast = false;

class NetworkMonitor {
  static NetworkMonitor? _instance;
  static NetworkMonitor get instance => _instance ??= NetworkMonitor._();

  NetworkMonitor._();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _periodicCheckTimer;
  bool _isBottomSheetShowing = false;
  bool _lastNetworkStatus = true; // Assume network is available initially
  bool _hasShownInitialToast = false; // Track if we've shown the initial toast

  /// Initialize network monitoring
  void initialize() {
    _startMonitoring();
    // Also check initial network status
    _checkInitialNetworkStatus();
    // Start periodic checks as backup
    _startPeriodicChecks();
  }

  /// Start monitoring network connectivity
  void _startMonitoring() {
    debugPrint('🔄 Starting real-time network monitoring...');
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _handleConnectivityChange,
      onError: (error) {
        debugPrint('❌ Network monitoring error: $error');
      },
    );
    debugPrint('✅ Real-time network monitoring started successfully');
  }

  /// Check initial network status
  void _checkInitialNetworkStatus() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final isConnected =
        connectivityResult.isNotEmpty &&
        connectivityResult.any((result) => result != ConnectivityResult.none);

    _lastNetworkStatus = isConnected;

    // If no network on startup, show bottom sheet
    if (!isConnected) {
      _hasShownInitialToast = true;
      _showNoNetworkBottomSheet();
    }
    // Don't show toast on initial startup if network is available
  }

  /// Start periodic network checks as backup
  void _startPeriodicChecks() {
    // debugPrint('⏰ Starting periodic network checks...');
    _periodicCheckTimer = Timer.periodic(const Duration(seconds: 1), (
      timer,
    ) async {
      final connectivityResult = await Connectivity().checkConnectivity();
      final isConnected =
          connectivityResult.isNotEmpty &&
          connectivityResult.any((result) => result != ConnectivityResult.none);

      // debugPrint(
      //   '⏰ Periodic check: ${connectivityResult.toString()} -> Connected: $isConnected',
      // );

      // Always trigger UI if status changed (more aggressive detection)
      if (isConnected != _lastNetworkStatus) {
        // debugPrint(
        //   '🔄 Periodic check detected network change: $_lastNetworkStatus -> $isConnected',
        // );
        _handleConnectivityChange(connectivityResult);
      }
    });
    //debugPrint('✅ Periodic network checks started (every 3 seconds)');
  }

  /// Handle connectivity changes
  void _handleConnectivityChange(List<ConnectivityResult> results) async {
    final isConnected =
        results.isNotEmpty &&
        results.any((result) => result != ConnectivityResult.none);

    // debugPrint(
    //   '🌐 Network change detected: ${results.toString()} -> Connected: $isConnected',
    // );

    // Always update status and show UI if there's a change
    if (isConnected != _lastNetworkStatus) {
      // debugPrint(
      //   '📡 Network status changed: $_lastNetworkStatus -> $isConnected',
      // );
      _lastNetworkStatus = isConnected;

      if (isConnected) {
        // debugPrint(
        //   '✅ Network restored - closing bottom sheet and showing toast',
        // );
        // Close bottom sheet if it's showing
        if (_isBottomSheetShowing) {
          _closeBottomSheet();
        }

        // Show toast when network is restored (after being lost)
        if (_hasShownInitialToast) {
          _showNetworkRestoredToast();
        }
      } else {
        debugPrint('❌ Network lost - showing bottom sheet');
        // Network lost - show bottom sheet
        _hasShownInitialToast = true; // Mark that we've shown the initial state
        _showNoNetworkBottomSheet();
      }
    } else {
      debugPrint('🔄 Network status unchanged: $isConnected');
    }
  }

  /// Show toast when network is restored
  void _showNetworkRestoredToast() {
    // Call SplashEvent when network is restored

    // if (Platform.isIOS) {
    //   return;
    // }
    // Utility.showSnackBar(
    //   context: kNavigatorKey.currentContext!,
    //   message: 'You are back online!',
    //   isIcon: false,
    // );
  }

  /// Show bottom sheet when no network
  void _showNoNetworkBottomSheet() {
    if (_isBottomSheetShowing) return; // Prevent multiple bottom sheets

    _isBottomSheetShowing = true;

    // Use the global navigator key to show bottom sheet
    final context = kNavigatorKey.currentContext;
    isToast = true;
    if (context != null) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => _NoNetworkBottomSheet(
          onRetry: () {
            _closeBottomSheet();
            _retryNetworkCheck();
          },
          onDismiss: () => _closeBottomSheet(),
        ),
      );
    }
  }

  /// Close the bottom sheet
  void _closeBottomSheet() {
    _isBottomSheetShowing = false;
    final context = kNavigatorKey.currentContext;
    if (context != null && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  /// Retry network check
  void _retryNetworkCheck() async {
    debugPrint('🔄 Manual retry network check...');
    final connectivityResult = await Connectivity().checkConnectivity();
    final isConnected =
        connectivityResult.isNotEmpty &&
        connectivityResult.any((result) => result != ConnectivityResult.none);

    debugPrint(
      '🔄 Manual retry result: ${connectivityResult.toString()} -> Connected: $isConnected',
    );

    if (isConnected) {
      debugPrint(
        '✅ Manual retry successful - closing bottom sheet and showing toast',
      );
      _closeBottomSheet();
      _showNetworkRestoredToast();
    } else {
      debugPrint('❌ Manual retry failed - still no network');
      // Force a UI update even if status hasn't changed
      _handleConnectivityChange(connectivityResult);
    }
  }

  /// Dispose resources
  void dispose() {
    debugPrint('🛑 Disposing NetworkMonitor...');
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
    _closeBottomSheet();
    debugPrint('✅ NetworkMonitor disposed');
  }

  /// Check current network status
  Future<bool> get isNetworkAvailable async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult.isNotEmpty &&
        connectivityResult.any((result) => result != ConnectivityResult.none);
  }

  /// Get detailed network status for debugging
  Future<Map<String, dynamic>> getNetworkStatus() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final isConnected =
        connectivityResult.isNotEmpty &&
        connectivityResult.any((result) => result != ConnectivityResult.none);

    return {
      'isConnected': isConnected,
      'connectivityResult': connectivityResult.toString(),
      'lastNetworkStatus': _lastNetworkStatus,
      'isBottomSheetShowing': _isBottomSheetShowing,
    };
  }

  /// Test network connectivity (for debugging)
  Future<void> testNetworkConnectivity() async {
    final status = await getNetworkStatus();
    debugPrint('Network Status: $status');

    // Test manual network check
    final isConnected = await isNetworkAvailable;
    debugPrint('Manual Network Check: $isConnected');
  }

  /// Force refresh network status (for manual testing)
  Future<void> forceRefreshNetworkStatus() async {
    debugPrint('🔄 Force refreshing network status...');
    final connectivityResult = await Connectivity().checkConnectivity();
    _handleConnectivityChange(connectivityResult);
  }
}

/// Bottom sheet widget for no network state
class _NoNetworkBottomSheet extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _NoNetworkBottomSheet({required this.onRetry, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.color202020,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimens.twentyFour),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: Dimens.edgeInsetsAll(Dimens.twentyFour),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: Dimens.fourty,
                height: Dimens.four,
                decoration: BoxDecoration(
                  color: AppColors.color808080,
                  borderRadius: BorderRadius.circular(Dimens.two),
                ),
              ),
              Dimens.boxHeight24,

              // No network icon
              Container(
                width: Dimens.eighty,
                height: Dimens.eighty,
                decoration: BoxDecoration(
                  color: AppColors.redColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: Dimens.fourty,
                  color: AppColors.redColor,
                ),
              ),
              Dimens.boxHeight16,

              // Title
              Text(
                'No Internet Connection',
                style: Styles.white18w400.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: Dimens.twenty,
                ),
                textAlign: TextAlign.center,
              ),
              Dimens.boxHeight8,

              // Description
              Text(
                'Please check your internet connection and try again.',
                style: Styles.white14w400.copyWith(
                  color: AppColors.colorC5C5C6,
                ),
                textAlign: TextAlign.center,
              ),
              Dimens.boxHeight24,

              // Retry button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  height: Dimens.fourtyEight,
                  width: double.infinity,
                  onTap: onRetry,
                  radius: Dimens.eight,
                  color: AppColors.primaryColor,
                  borderColor: AppColors.transparent,
                  text: 'Retry',
                  textStyle: Styles.black14w400.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: Dimens.sixteen,
                  ),
                ),
              ),
              Dimens.boxHeight16,
            ],
          ),
        ),
      ),
    );
  }
}
