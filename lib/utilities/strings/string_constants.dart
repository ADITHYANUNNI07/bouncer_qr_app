import 'package:flutter_dotenv/flutter_dotenv.dart';

/// class for String Constants used in the app
class StringConstants {
  // Load the .env file
  Future<void> loadDotenv() async {
    await dotenv.load();
  }

  // Access the API key
  static String apiKey = dotenv.env['TMDB_API_KEY'] ?? '';
  static const String base64EncodedToken =
      'bGUtb2ZmZXJzOmFkbWluQGxlLW9mZmVycy5jb20=';
  static const String baseUrl = 'https://api.compasnow.app';
  // 'https://compas-6jpv.onrender.com';
  static const String stripeBase = 'https://api.stripe.com/v1/payment_methods';
  static const appName = 'Compas NOW';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w1280';
  static const String videoBaseUrl = 'https://asset.le-offers.com/';
  static const String googleBaseUrl = 'https://maps.googleapis.com/maps/api/';
  static const googleKey = 'AIzaSyBYqVdpvJVhO2M63tE5SEZb2DXT2AEx4Hk';
  static String pkEY = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
  static String skEY = dotenv.env['STRIPE_SECRET_KEY'] ?? '';

  static String intailCountryCode = 'IN';
  static String bioSessionId = '1737550496343';
  static String bioAgentId = '6790ea3576ff62426248e925';
  static String assetsSessionId = '1737974574102';
  static String assetsAgentId = '679760f1f1ffe2f9b423b6f4';
  static String postalCode = '30025';
}
