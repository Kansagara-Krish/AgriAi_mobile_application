import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/diagnostic_models.dart';

class WhatsAppReportException implements Exception {
  const WhatsAppReportException(this.code);

  final String code;
}

class ApiService {
  String baseUrl;
  String? authToken;

  ApiService({String? baseUrl})
    : baseUrl = _normalizeInitialBaseUrl(
        baseUrl ??
            (kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api'),
      );

  void updateBaseUrl(String newUrl) {
    baseUrl = normalizeBaseUrl(newUrl);
  }

  static String normalizeBaseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !const {'http', 'https'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Enter a valid HTTP or HTTPS server URL.');
    }
    if (uri.scheme == 'http' && !_isLocalOrPrivateHost(uri.host)) {
      throw const FormatException(
        'Use HTTP only for local/private servers; public servers require HTTPS.',
      );
    }

    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    var normalized = uri;
    if (kIsWeb && uri.host == '10.0.2.2') {
      normalized = uri.replace(host: '127.0.0.1');
    }
    return normalized
        .replace(path: path.endsWith('/api') ? path : '$path/api')
        .toString();
  }

  static String _normalizeInitialBaseUrl(String value) {
    try {
      return normalizeBaseUrl(value);
    } on FormatException {
      return value.trim();
    }
  }

  static bool isCredentialUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return false;
    }
    if (uri.scheme == 'https') return true;
    if (uri.scheme != 'http') return false;
    return _isLocalOrPrivateHost(uri.host);
  }

  static bool _isLocalOrPrivateHost(String value) {
    var host = value.toLowerCase();
    if (host.startsWith('[') && host.endsWith(']')) {
      host = host.substring(1, host.length - 1);
    }
    if (host.endsWith('.')) {
      host = host.substring(0, host.length - 1);
    }
    if (const {'localhost', '::1'}.contains(host) ||
        host.endsWith('.localhost') ||
        host.endsWith('.local')) {
      return true;
    }

    final octetStrings = host.split('.');
    if (octetStrings.length == 4) {
      final octets = <int>[];
      for (final octet in octetStrings) {
        final parsedOctet = int.tryParse(octet);
        if (parsedOctet == null ||
            parsedOctet < 0 ||
            parsedOctet > 255 ||
            octet != parsedOctet.toString()) {
          return false;
        }
        octets.add(parsedOctet);
      }

      final first = octets[0];
      final second = octets[1];
      return first == 10 ||
          first == 127 ||
          (first == 172 && second >= 16 && second <= 31) ||
          (first == 192 && second == 168) ||
          (first == 169 && second == 254);
    }

    final firstHextet = host.split(':').first;
    final firstValue = int.tryParse(firstHextet, radix: 16);
    return firstValue != null &&
        ((firstValue & 0xfe00) == 0xfc00 || (firstValue & 0xffc0) == 0xfe80);
  }

  bool get isCredentialTransportSecure => isCredentialUrl(baseUrl);

  String get serverRoot {
    if (baseUrl.endsWith('/api')) {
      return baseUrl.substring(0, baseUrl.length - 4);
    }
    return baseUrl;
  }

  String getAbsoluteAssetUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return '';
    if (relativePath.startsWith('http://') ||
        relativePath.startsWith('https://')) {
      return relativePath;
    }
    final cleanPath = relativePath.startsWith('/')
        ? relativePath
        : '/$relativePath';
    return '$serverRoot$cleanPath';
  }

  Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'healthy';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getModelStatus() async {
    final response = await http
        .get(Uri.parse('$baseUrl/models/status'))
        .timeout(const Duration(seconds: 6));
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to fetch model status: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> getFarmPlanner({
    String? crop,
    String? language,
    required double latitude,
    required double longitude,
    String? locationLabel,
  }) async {
    final token = authToken;
    if (token == null || token.isEmpty) {
      throw StateError('Authentication is required to open the Farm Planner.');
    }
    _requireSecureCredentialTransport();
    final uri = Uri.parse('$baseUrl/farm/planner');
    // Send only approximate coordinates (~1 km); keep them out of URL/access logs.
    final body = <String, dynamic>{
      'latitude': double.parse(latitude.toStringAsFixed(2)),
      'longitude': double.parse(longitude.toStringAsFixed(2)),
      if (locationLabel != null && locationLabel.trim().isNotEmpty)
        'location_label': locationLabel.trim(),
      if (language != null && language.trim().isNotEmpty)
        'language': language.trim(),
      if (crop != null && crop.trim().isNotEmpty) 'crop': crop.trim(),
    };
    final response = await _responseWithoutRedirect(
      'POST',
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode(body),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
    }
    throw Exception(
      'Failed to load the Farm Planner (${response.statusCode}).',
    );
  }

  Future<List<CropModel>> getCrops() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/crops'))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['crops'] as List<dynamic>? ?? [];
        return list
            .map((e) => CropModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Fallback local list
    }
    return [
      CropModel(
        name: 'Guava',
        scientificName: 'Psidium guajava',
        description: 'Tropical fruit vulnerable to canker and rust.',
        diseases: [
          'Guava_Healthy',
          'Guava_algal_leaf_spot',
          'Guava_anthrecnose',
          'Guava_Fungal infection',
          'Guava_Magnesium',
          'Guava_Nitrogen',
          'Guava_phosphorus',
          'Guava_pottasium',
          'Guava_Rust_fungal',
        ],
        optimalPhRange: '6.0 - 7.5',
        optimalEcRange: '< 1800 µS/cm',
      ),
      CropModel(
        name: 'Papaya',
        scientificName: 'Carica papaya',
        description: 'Sensitive to mosaic and anthracnose rot.',
        diseases: [
          'Papaya_Healthy',
          'Papaya_Anthracnose _ Cercospora',
          'Papaya_Bacterial Leaf Spot',
          'Papaya_blackspot',
          'Papaya_Leaf_curl_viral_diseases',
          'Papaya_magnesiuam',
          'Papaya_Mosaic',
          'Papaya_Nitrogen',
          'Papaya_Pottasium',
        ],
        optimalPhRange: '6.0 - 7.0',
        optimalEcRange: '< 1500 µS/cm',
      ),
      CropModel(
        name: 'Brinjal',
        scientificName: 'Solanum melongena',
        description: 'Eggplant affected by wilt and little leaf.',
        diseases: [
          'Brinjal_Healthy',
          'Brinjal_Early_Leaf_spot',
          'Brinjal_Eggplant Wilt Disease',
          'Brinjal_Leaf_curl',
          'Brinjal_Little_leaf',
          'Brinjal_Magnessium',
          'Brinjal_Mosaic',
          'Brinjal_Nitrogen',
          'Brinjal_pest_damage',
          'Brinjal_Pottasium',
        ],
        optimalPhRange: '5.5 - 6.8',
        optimalEcRange: '< 2000 µS/cm',
      ),
      CropModel(
        name: 'Castor',
        scientificName: 'Ricinus communis',
        description: 'Major oilseed prone to bacterial blight.',
        diseases: [
          'Castor_Healthy',
          'Castor_Alternia Leaf Blight',
          'Castor_Bacterial Leaf Blight',
          'Castor_Cercospera Leaf Spot',
          'Castor_Peast_disease',
          'Castor_Pottassium',
          'Castor_Wilt',
        ],
        optimalPhRange: '5.5 - 7.0',
        optimalEcRange: '< 2000 µS/cm',
      ),
      CropModel(
        name: 'Cumin',
        scientificName: 'Cuminum cyminum',
        description: 'Valuable spice vulnerable to wilt and mildew.',
        diseases: [
          'Cumin_Healthy',
          'Cumin_Alternatia Blight',
          'Cumin_insect_infection',
          'Cumin_Powdery_Mildew',
          'Cumin_Wilt',
        ],
        optimalPhRange: '6.8 - 8.2',
        optimalEcRange: '< 1600 µS/cm',
      ),
    ];
  }

  Future<LeafPredictionResult> predictLeafDisease({
    required Uint8List imageBytes,
    required String filename,
    String? crop,
  }) async {
    final uri = Uri.parse('$baseUrl/disease/predict');
    final request = http.MultipartRequest('POST', uri);
    request.followRedirects = false;
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      _requireSecureCredentialTransport();
      request.headers['Authorization'] = 'Bearer $token';
    }

    final ext = filename.split('.').last.toLowerCase();
    final mediaType = (ext == 'png')
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: filename,
        contentType: mediaType,
      ),
    );

    if (crop != null && crop.isNotEmpty) {
      request.fields['crop'] = crop;
    }

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final jsonMap = json.decode(utf8.decode(response.bodyBytes));
      return LeafPredictionResult.fromJson(jsonMap);
    }
    throw Exception(
      'Leaf prediction failed (${response.statusCode}): ${response.body}',
    );
  }

  Future<SoilPredictionResult> predictSoilHealth({
    required String crop,
    required Map<String, dynamic> soilReadings,
  }) async {
    final uri = Uri.parse('$baseUrl/soil/predict');
    final body = json.encode({'crop': crop, 'soil_readings': soilReadings});
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      _requireSecureCredentialTransport();
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await _responseWithoutRedirect(
      'POST',
      uri,
      headers: headers,
      body: body,
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode == 200) {
      final jsonMap = json.decode(utf8.decode(response.bodyBytes));
      return SoilPredictionResult.fromJson(jsonMap);
    }
    throw Exception(
      'Soil prediction failed (${response.statusCode}): ${response.body}',
    );
  }

  Future<IntegratedAnalysisResult> analyzeMultimodal({
    required String crop,
    bool isPairedSample = true,
    Uint8List? imageBytes,
    String? filename,
    Map<String, dynamic>? soilReadings,
  }) async {
    final uri = Uri.parse('$baseUrl/integration/analyze');
    final request = http.MultipartRequest('POST', uri);
    request.followRedirects = false;
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      _requireSecureCredentialTransport();
      request.headers['Authorization'] = 'Bearer $token';
    }

    request.fields['crop'] = crop;
    request.fields['is_paired_sample'] = isPairedSample.toString();

    if (soilReadings != null && soilReadings.isNotEmpty) {
      request.fields['soil_readings'] = json.encode(soilReadings);
    }

    if (imageBytes != null && filename != null) {
      final ext = filename.split('.').last.toLowerCase();
      final mediaType = (ext == 'png')
          ? MediaType('image', 'png')
          : MediaType('image', 'jpeg');
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: filename,
          contentType: mediaType,
        ),
      );
    }

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 40),
    );
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final jsonMap = json.decode(utf8.decode(response.bodyBytes));
      return IntegratedAnalysisResult.fromJson(jsonMap);
    }
    throw Exception(
      'Integrated analysis failed (${response.statusCode}): ${response.body}',
    );
  }

  Future<Map<String, dynamic>> generateRecommendations({
    required String crop,
    required String conditionOrParameter,
    String? parameterLevel,
    Map<String, double>? soilReadings,
  }) async {
    final uri = Uri.parse('$baseUrl/recommendations/generate');
    final body = json.encode({
      'crop': crop,
      'condition_or_parameter': conditionOrParameter,
      'parameter_level': ?parameterLevel,
      'soil_readings': ?soilReadings,
    });

    final response = await http
        .post(uri, headers: {'Content-Type': 'application/json'}, body: body)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }
    throw Exception(
      'Recommendations query failed (${response.statusCode}): ${response.body}',
    );
  }

  Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    String? conversationId,
    String? diagnosisId,
    List<String>? diagnosisIds,
    List<String>? imagesBase64,
    required String language,
  }) async {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) {
      throw ArgumentError.value(message, 'message', 'Message cannot be empty.');
    }

    final token = authToken;
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      _requireSecureCredentialTransport();
      headers['Authorization'] = 'Bearer $token';
    }

    final cleanIds = (diagnosisIds ?? const <String>[])
        .where((id) => id.trim().isNotEmpty)
        .toList();
    final cleanImages = (imagesBase64 ?? const <String>[])
        .where((b) => b.trim().isNotEmpty)
        .toList();
    final primaryId = (diagnosisId != null && diagnosisId.isNotEmpty)
        ? diagnosisId
        : (cleanIds.isNotEmpty ? cleanIds.first : null);

    final body = <String, dynamic>{
      'message': cleanMessage,
      'language': language,
      'conversation_id': ?conversationId,
      'diagnosis_id': ?primaryId,
      if (cleanIds.isNotEmpty) 'diagnosis_ids': cleanIds,
      if (cleanImages.isNotEmpty) 'images_base64': cleanImages,
    };
    final response = await _responseWithoutRedirect(
      'POST',
      Uri.parse('$baseUrl/chat'),
      headers: headers,
      body: json.encode(body),
    ).timeout(const Duration(seconds: 60));

    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }

    var detail = response.body;
    try {
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
        detail = decoded['detail'].toString();
      }
    } on FormatException {
      // Keep the response body as the error detail when it is not JSON.
    }
    throw Exception('Chat request failed (${response.statusCode}): $detail');
  }

  Map<String, String> _chatHeaders() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = authToken;
    if (token != null && token.isNotEmpty) {
      _requireSecureCredentialTransport();
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<List<Map<String, dynamic>>> getVoiceNotes() async {
    final response = await _responseWithoutRedirect(
      'GET',
      Uri.parse('$baseUrl/notes'),
      headers: _chatHeaders(),
    ).timeout(const Duration(seconds: 20));
    if (response.statusCode == 200) {
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      final items = decoded is Map ? decoded['notes'] : null;
      return items is List
          ? items
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
          : const [];
    }
    throw Exception('Could not sync field notes (${response.statusCode}).');
  }

  Future<Map<String, dynamic>> saveVoiceNote({
    required String noteId,
    required String title,
    required String transcript,
    required String language,
    required DateTime createdAt,
    required DateTime updatedAt,
    required bool isDeleted,
    required List<Map<String, String>> photos,
  }) async {
    final response = await _responseWithoutRedirect(
      'PUT',
      Uri.parse('$baseUrl/notes/$noteId'),
      headers: _chatHeaders(),
      body: json.encode({
        'title': title,
        'transcript': transcript,
        'language': language,
        'created_at': createdAt.toUtc().toIso8601String(),
        'updated_at': updatedAt.toUtc().toIso8601String(),
        'is_deleted': isDeleted,
        'photos': isDeleted ? const [] : photos,
      }),
    ).timeout(const Duration(seconds: 45));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }
    throw Exception('Could not sync field note (${response.statusCode}).');
  }

  Future<Uint8List> getVoiceNotePhoto(String noteId, String photoId) async {
    final response = await _responseWithoutRedirect(
      'GET',
      Uri.parse('$baseUrl/notes/$noteId/photos/$photoId'),
      headers: _chatHeaders(),
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode == 200) return response.bodyBytes;
    throw Exception('Could not load note photo (${response.statusCode}).');
  }

  Future<List<Map<String, dynamic>>> getChatConversations() async {
    final response = await _responseWithoutRedirect(
      'GET',
      Uri.parse('$baseUrl/chat/conversations'),
      headers: _chatHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final list = data['conversations'] as List<dynamic>? ?? [];
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    throw Exception('Failed to load previous chats (${response.statusCode})');
  }

  Future<Map<String, dynamic>> getChatHistory(String conversationId) async {
    final response = await _responseWithoutRedirect(
      'GET',
      Uri.parse('$baseUrl/chat/history/$conversationId'),
      headers: _chatHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }
    throw Exception('Failed to load chat history (${response.statusCode})');
  }

  Future<Map<String, dynamic>?> renameChatConversation(
    String conversationId,
    String title,
  ) async {
    final response = await _responseWithoutRedirect(
      'PATCH',
      Uri.parse('$baseUrl/chat/history/$conversationId/rename'),
      headers: _chatHeaders(),
      body: json.encode({'title': title.trim()}),
    ).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic> &&
          data['conversation'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(
          data['conversation'] as Map<String, dynamic>,
        );
      }
    }
    return null;
  }

  Future<bool> deleteChatConversation(String conversationId) async {
    final response = await _responseWithoutRedirect(
      'DELETE',
      Uri.parse('$baseUrl/chat/history/$conversationId'),
      headers: _chatHeaders(),
    ).timeout(const Duration(seconds: 10));
    return response.statusCode == 200;
  }

  Future<List<DiagnosisRecordModel>> getHistory({
    int skip = 0,
    int limit = 50,
    String? crop,
  }) async {
    String url = '$baseUrl/history?skip=$skip&limit=$limit';
    if (crop != null && crop.isNotEmpty && crop != 'All') {
      url += '&crop=${Uri.encodeComponent(crop)}';
    }

    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final list = data['records'] as List<dynamic>? ?? [];
      return list
          .map((e) => DiagnosisRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(
      'Failed to fetch history (${response.statusCode}): ${response.body}',
    );
  }

  Future<List<DiagnosisRecordModel>> getMyReports() async {
    final token = authToken;
    if (token == null || token.isEmpty) {
      throw Exception('Authentication required to load personal reports.');
    }
    _requireSecureCredentialTransport();
    final response = await _responseWithoutRedirect(
      'GET',
      Uri.parse('$baseUrl/reports/mine'),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      final list = data['records'] as List<dynamic>? ?? [];
      return list
          .map((e) => DiagnosisRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(
      'Failed to fetch personal reports (${response.statusCode}): ${response.body}',
    );
  }

  Future<void> sendMyReportOnWhatsApp(String recordId) async {
    final token = authToken;
    if (token == null || token.isEmpty) {
      throw StateError(
        'Authentication is required to send a report on WhatsApp.',
      );
    }
    _requireSecureCredentialTransport();
    final response = await _responseWithoutRedirect(
      'POST',
      Uri.parse('$baseUrl/reports/${Uri.encodeComponent(recordId)}/whatsapp'),
      headers: {'Authorization': 'Bearer $token'},
    ).timeout(const Duration(seconds: 90));
    if (response.statusCode == 200) return;

    var code = 'whatsapp_delivery_failed';
    try {
      final decoded = json.decode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
        code = decoded['detail'].toString();
      }
    } on FormatException {
      // Keep the generic error code for non-JSON responses.
    }
    throw WhatsAppReportException(code);
  }

  void _requireSecureCredentialTransport() {
    if (!isCredentialTransportSecure) {
      throw StateError(
        'Authenticated requests require HTTPS except for local development endpoints.',
      );
    }
  }

  Future<http.Response> _responseWithoutRedirect(
    String method,
    Uri uri, {
    required Map<String, String> headers,
    String? body,
  }) async {
    final client = http.Client();
    try {
      final request = http.Request(method, uri)
        ..followRedirects = false
        ..headers.addAll(headers);
      if (body != null) request.body = body;
      return await http.Response.fromStream(await client.send(request));
    } finally {
      client.close();
    }
  }

  Future<DiagnosisRecordModel> getHistoryDetail(String recordId) async {
    final uri = Uri.parse('$baseUrl/history/$recordId');
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return DiagnosisRecordModel.fromJson(data);
    }
    throw Exception('Failed to fetch record $recordId');
  }

  Future<bool> deleteHistoryRecord(int id) async {
    final uri = Uri.parse('$baseUrl/history/$id');
    final response = await http
        .delete(uri)
        .timeout(const Duration(seconds: 10));
    return response.statusCode == 200;
  }

  Future<DiagnosisRecordModel?> renameHistoryRecord(
    String recordId,
    String customName,
  ) async {
    final uri = Uri.parse('$baseUrl/history/$recordId/rename');
    final response = await http
        .patch(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'custom_name': customName.trim()}),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic> &&
          data['record'] is Map<String, dynamic>) {
        return DiagnosisRecordModel.fromJson(
          data['record'] as Map<String, dynamic>,
        );
      }
    }
    return null;
  }

  Future<bool> markAllHistoryViewed() async {
    try {
      final uri = Uri.parse('$baseUrl/history/mark-viewed');
      final response = await http.post(uri).timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markHistoryRecordViewed(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/history/$id/viewed');
      final response = await http
          .patch(uri)
          .timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
