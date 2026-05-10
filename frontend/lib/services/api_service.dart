// lib/services/api_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:frontend/core/user_session.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    //defaultValue: 'http://10.0.2.2:8000',
    //defaultValue: 'http://10.0.2.2:8000',
    defaultValue: 'http://127.0.0.1:8000',
  );

  // ============ REGISTER ============
  static Future<Map<String, dynamic>> registerUser({
    required String supabaseUid,
    required String name,
    required String email,
    required String role,
    bool shareLocation = false,
    double? latitude,
    double? longitude,
  }) async {
    final url = Uri.parse('$baseUrl/register');

    final Map<String, dynamic> body = {
      "supabase_uid": supabaseUid,
      "name": name,
      "email": email,
      "role": role,
      "location": shareLocation && latitude != null && longitude != null
          ? "$latitude,$longitude"
          : null,
      "latitude": shareLocation ? latitude : null,
      "longitude": shareLocation ? longitude : null,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        "Register failed [${response.statusCode}]: ${response.body}",
      );
    }
  }

  // ============ LOGIN with supabase ============

  static Future<String> loginWithSupabase({
    required String supabaseUid,
    required String email,
  }) async {
    final url = Uri.parse("$baseUrl/auth/supabase-login");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"supabase_uid": supabaseUid, "email": email}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Supabase backend login failed [${response.statusCode}]: ${response.body}",
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    return data['access_token'];
  }

  // ============ LOGIN ============
  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("$baseUrl/login");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: {"username": email, "password": password},
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Login failed [${response.statusCode}]: ${response.body}",
      );
    }
    final Map<String, dynamic> data = jsonDecode(response.body);
    return data['access_token'];
  }

  // ============ /GET ME ============
  static Future<Map<String, dynamic>> getMe(String token) async {
    final url = Uri.parse("$baseUrl/me");

    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        "Get /me failed [${response.statusCode}]: ${response.body}",
      );
    }
  }

  // ================= UPDATE USER PROFILE =================
  static Future<Map<String, dynamic>> updateUserProfile({
    required String name,
    required String email,
    String? password, // اختياري
    required String token, //لتوثيق المستخدم
  }) async {
    final url = Uri.parse('$baseUrl/me');

    final Map<String, dynamic> body = {
      "name": name,
      "email": email,
      if (password != null && password.isNotEmpty) "password": password,
    };

    final response = await http.put(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${UserSession.token}",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Update profile failed [${response.statusCode}]: ${response.body}",
      );
    }
    return jsonDecode(response.body);
  }

  // ================= UPDATE USER LOCATION =================
  static Future<void> updateUserLocation({
    required double latitude,
    required double longitude,
    required String token,
  }) async {
    final response = await http.put(
      Uri.parse("$baseUrl/users/location"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"latitude": latitude, "longitude": longitude}),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update location");
    }
  }

  // ========================== ADD FARM (To: Farmer) ====================
  static Future<void> addFarm({
    required String name,
    required String location,
    required List<String> fruits,
    required bool isOpen,
    required double latitude,
    required double longitude,
    required List<Map<String, dynamic>> crops,
    String? imageUrl,
    required int foundedYear,
  }) async {
    final token = UserSession.token;

    final url = Uri.parse("$baseUrl/farms");

    final body = {
      "name": name,
      "location": location, // وصف نصي للمكان (مثلا JED)
      "fruits": fruits,
      "is_open": isOpen,
      "latitude": latitude,
      "longitude": longitude,
      "crops": crops,
      if (imageUrl != null) "image_url": imageUrl,
      if (foundedYear != null) "founded_year": foundedYear,
    };

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Add farm failed: ${response.body}");
    }
    final data = jsonDecode(response.body);
    return data['farm_id'];
  }

  // ========================= UPDATE FARM (To: FARMER) ================
  static Future<void> updateFarm({
    required int farmId,
    required String name,
    required String location,
    required List<String> fruits,
    required bool isOpen,
    required double latitude,
    required double longitude,
    String? imageUrl,
    int? foundedYear,
    List<Map<String, dynamic>>? crops,
  }) async {
    final token = UserSession.token;

    final url = Uri.parse("$baseUrl/farms/$farmId");

    final body = {
      "name": name,
      "location": location,
      "fruits": fruits,
      "is_open": isOpen,
      "latitude": latitude,
      "longitude": longitude,
      if (imageUrl != null) "image_url": imageUrl,
      if (foundedYear != null) "founded_year": foundedYear,
      if (crops != null) "crops": crops,
    };

    final response = await http.put(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception("Update farm failed: ${response.body}");
    }
  }

  // ======================= SHOW FARM (To: SHOPPER) ================
  static Future<List<dynamic>> getAllFarms() async {
    final token = UserSession.token;

    final url = Uri.parse("$baseUrl/farms");

    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load farms: ${response.body}");
    }
  }

  // ========================== GET MY FARMS (Farmer) ====================

  static Future<List<dynamic>> getMyFarms() async {
    final token = UserSession.token;

    final url = Uri.parse("$baseUrl/farms/me");

    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (token == null) {
      throw Exception("User not authenticated");
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception("Failed to load my farms: ${response.body}");
    }
  }

  // =========================== GET FARM BY ID ==========================
  static Future<Map<String, dynamic>> getFarmById(int farmId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/farms/me"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );

    if (response.statusCode == 200) {
      final farms = jsonDecode(response.body) as List;

      return farms.firstWhere(
        (f) => f['farm_id'] == farmId,
        orElse: () => throw Exception("Farm not found"),
      );
    } else {
      throw Exception("Failed to load farm");
    }
  }

  // ====================== GET PUBLIC FARM BY ID ======================
  static Future<Map<String, dynamic>> getPublicFarmById(int farmId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/farms/$farmId"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load farm");
    }
  }

  // ========================== DELETE FARM (Farmer) ====================
  static Future<void> deleteFarm(int farmId) async {
    final token = UserSession.token;

    final url = Uri.parse("$baseUrl/farms/$farmId");

    final response = await http.delete(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to delete farm: ${response.body}");
    }
  }

  // ======================= WEATHER =======================
  static Future<Map<String, dynamic>> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final url = Uri.parse("$baseUrl/weather?lat=$latitude&lon=$longitude");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        "Failed to load weather: [${response.statusCode}] ${response.body}",
      );
    }
  }

  // ======================= FARM/CROP IMAGE UPLOADING =======================
  static Future<String> uploadImage(dynamic image, {String? fileName}) async {
    final uri = Uri.parse("$baseUrl/upload");

    final request = http.MultipartRequest('POST', uri);

    //request.headers['Authorization'] = "Bearer ${UserSession.token}";

    if (kIsWeb) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          image,
          filename: fileName ?? "image.png",
        ),
      );
    } else {
      request.files.add(await http.MultipartFile.fromPath('file', image.path));
    }

    final response = await request.send();
    final res = await http.Response.fromStream(response);

    if (response.statusCode == 200) {
      final data = jsonDecode(res.body);

      return data['url'] ?? "";
    } else {
      throw Exception("Upload failed");
    }
  }

  // ======================= GETTING CROP FARM =======================

  static Future<List<dynamic>> getFarmCrops(int farmId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/farms/$farmId/crops"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load crops");
    }
  }

  // ======================= REMINDERS =======================
  static Future<Map<String, dynamic>> addReminder({
    required String fruitName,
    int? farmId,
    String? imageUrl,
    String? message,
    String? bloomDate,
    double? avgTemp,
    double? humidity,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/reminders"),
      headers: {
        "Authorization": "Bearer ${UserSession.token}",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "fruit_name": fruitName,
        "farm_id": farmId,
        "image_url": imageUrl,
        "message": message ?? "",
        "bloom_date": bloomDate,
        "avg_temp": avgTemp,
        "humidity": humidity,
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Failed to add reminder: ${res.body}");
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getReminders() async {
    final response = await http.get(
      Uri.parse("$baseUrl/reminders"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load reminders: ${response.body}");
    }
  }

  static Future<void> markReminderAsRead(int id) async {
    await http.put(
      Uri.parse("$baseUrl/reminders/$id/read"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );
  }

  static Future<void> deleteReminder(int id) async {
    await http.delete(
      Uri.parse("$baseUrl/reminders/$id"),
      headers: {"Authorization": "Bearer ${UserSession.token}"},
    );
  }
}
