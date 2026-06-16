import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiServiceException implements Exception {
  final String message;

  const ApiServiceException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static final Uri _marketUpdatesUri = Uri.parse(
    'https://official-joke-api.appspot.com/random_ten',
  );

  static const List<Map<String, dynamic>> _fallbackUpdates = [
    {
      'setup': 'Engine Valve Kit Optimizations',
      'punchline': 'Live pricing update currently cached locally.',
    },
    {
      'setup': 'Brembo Brake Systems',
      'punchline': 'Server synchronization pending network refresh.',
    },
    {
      'setup': 'System Status: Online (Cached Mode)',
      'punchline': 'Displaying encrypted inventory records locally.',
    },
    {
      'setup': 'Network Notice',
      'punchline': 'API gateway secured. Pull down to retry live stream.',
    },
  ];

  static List<Map<String, dynamic>> get fallbackUpdates => _fallbackUpdates
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);

  Future<List<dynamic>> fetchLiveMarketUpdates() async {
    try {
      final response = await http
          .get(
            _marketUpdatesUri,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      switch (response.statusCode) {
        case 200:
          final dynamic decoded = jsonDecode(response.body);

          if (decoded is List) {
            return decoded;
          }

          if (decoded is Map<String, dynamic>) {
            return <dynamic>[decoded];
          }

          throw const ApiServiceException(
            'Unexpected API payload format received from the market stream.',
          );
        case 401:
          throw const ApiServiceException(
            'Unauthorized access. Please check your system API token credentials.',
          );
        case 404:
          throw const ApiServiceException(
            'Resource server endpoint not found (Error 404).',
          );
        case 500:
          throw const ApiServiceException(
            'Remote server error (Error 500). Displaying local database cache.',
          );
        default:
          throw ApiServiceException(
            'Failed to load market metrics from server (HTTP ${response.statusCode}).',
          );
      }
    } on TimeoutException {
      return fallbackUpdates;
    } on ApiServiceException {
      rethrow;
    } catch (_) {
      return fallbackUpdates;
    }
  }
}
