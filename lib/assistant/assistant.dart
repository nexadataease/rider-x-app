// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:typed_data';
import 'package:dipsatch/screen/login.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RequestAssistant {
  /// Generic request handler
  static Future<dynamic> sendRequest(
    String url, {
    String method = "GET", // default is GET
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    try {
      // Default headers
      Map<String, String> requestHeaders = {
        'Content-Type': 'application/json',
      };

      // Merge custom headers
      if (headers != null) {
        requestHeaders.addAll(headers);
      }

      http.Response httpResponse;

      switch (method.toUpperCase()) {
        case "POST":
          httpResponse = await http.post(
            Uri.parse(url),
            headers: requestHeaders,
            body: jsonEncode(body ?? {}),
          );
          break;

        case "PUT":
          httpResponse = await http.put(
            Uri.parse(url),
            headers: requestHeaders,
            body: jsonEncode(body ?? {}),
          );
          break;

        case "DELETE":
          httpResponse = await http.delete(
            Uri.parse(url),
            headers: requestHeaders,
          );
          break;

        case "GET":
        default:
          httpResponse = await http.get(
            Uri.parse(url),
            headers: requestHeaders,
          );
      }

      // Parse response
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return jsonDecode(httpResponse.body);
      } else {
        return "Error: ${httpResponse.statusCode}, ${httpResponse.body}";
      }
    } catch (e) {
      return "Exception occurred: $e";
    }
  }

  // Optional shortcuts for convenience
  static Future<dynamic> get(String url, {Map<String, String>? headers}) =>
      sendRequest(url, method: "GET", headers: headers);

  static Future<dynamic> post(String url, Map<String, dynamic> body,
          {Map<String, String>? headers}) =>
      sendRequest(url, method: "POST", body: body, headers: headers);

  static Future<dynamic> put(String url, Map<String, dynamic> body,
          {Map<String, String>? headers}) =>
      sendRequest(url, method: "PUT", body: body, headers: headers);

  static Future<dynamic> delete(String url, {Map<String, String>? headers}) =>
      sendRequest(url, method: "DELETE", headers: headers);
}

class RiderXApi {
 //final String baseUrl = "https://dataease-backend.vercel.app";
  final String baseUrl = "http://localhost:3000";


  

  /// Register - Get JWT Token
  Future<Map<String, dynamic>> register(
    String fullName,
    String email,
    String password,
    String phoneNumber,
    Uint8List? imageBytes, // changed
  ) async {
    final uri = Uri.parse("$baseUrl/api/v2/auth/register");

    var request = http.MultipartRequest("POST", uri);

    request.fields["fullName"] = fullName;
    request.fields["email"] = email;
    request.fields["password"] = password;
    request.fields["phoneNumber"] = phoneNumber;
    request.fields["userType"] = "user";

    if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          "profilePic", // MUST match backend
          imageBytes,
          filename: "profile.jpg",
          contentType: MediaType.parse("image/jpeg"),
        ),
      );
    }

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);

    final data = jsonDecode(responseData.body);

    if (response.statusCode == 201 && data["success"] == true) {
      //print("response $data");
      return data["data"];
    } else {
      throw Exception(data["message"] ?? "Registration failed");
    }
  }

  

  

  /// LOGIN - Get JWT Token
 Future<Map<String, dynamic>> login(String email, String password) async {
  final url = Uri.parse("$baseUrl/auth/login");

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"email": email, "password": password}),
  );

  final data = jsonDecode(response.body);
  final ok = response.statusCode >= 200 && response.statusCode < 300;
  if (!ok || data is! Map || data['token'] == null) {
    final msg = (data is Map ? data['message'] : null) ?? 'Login failed';
    throw Exception(msg.toString());
  }
  return Map<String, dynamic>.from(data);
}

  
Map<String, String> _authHeaders(String token) => {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

void _ensureOk(http.Response res) {
  if (res.statusCode >= 200 && res.statusCode < 300) return;
  if (res.statusCode == 401) {
    throw Exception('Session expired. Please log in again.');
  }
  String msg = 'Request failed (${res.statusCode})';
  try {
    final body = jsonDecode(res.body);
    if (body is Map && body['message'] != null) {
      final m = body['message'];
      msg = m is List ? m.join(', ') : m.toString();
    }
  } catch (_) {}
  throw Exception(msg);
}

  
  Future<dynamic> _call(String method, String path,
    {String? token, Map<String, dynamic>? body}) async {
  final uri = Uri.parse('$baseUrl$path');
  final headers = token == null
      ? {'Content-Type': 'application/json'}
      : _authHeaders(token);
  final http.Response res;
  switch (method) {
    case 'POST':
      res = await http.post(uri, headers: headers, body: jsonEncode(body ?? {}));
      break;
    case 'PATCH':
      res = await http.patch(uri, headers: headers, body: jsonEncode(body ?? {}));
      break;
    default:
      res = await http.get(uri, headers: headers);
  }
  _ensureOk(res);
  return res.body.isEmpty ? null : jsonDecode(res.body);
}

// ---------- customer ----------
Future<Map<String, dynamic>> createOrder(
  String token, {
  required String vehicleType,
  required String packageDescription,
  required String recipientPhone,
  required Map<String, dynamic> pickup,
  required Map<String, dynamic> dropoff,
}) async =>
    Map<String, dynamic>.from(await _call('POST', '/orders', token: token, body: {
      'vehicleType': vehicleType,
      'packageDescription': packageDescription,
      'recipientPhone': recipientPhone,
      'pickup': pickup,
      'dropoff': dropoff,
    }));

/// Returns Paystack data: authorization_url, access_code, reference
Future<Map<String, dynamic>> payOrder(String token, String id) async =>
    Map<String, dynamic>.from(await _call('POST', '/orders/$id/pay', token: token));

Future<bool> verifyPayment(String reference) async {
  try {
    final r = await _call(
        'GET', '/payments/verify?reference=${Uri.encodeQueryComponent(reference)}');
    return r is Map && r['paid'] == true;
  } catch (_) {
    return false; // not paid yet
  }
}

Future<Map<String, dynamic>> getOrder(String token, String id) async =>
    Map<String, dynamic>.from(await _call('GET', '/orders/$id', token: token));

Future<void> cancelOrder(String token, String id) =>
    _call('PATCH', '/orders/$id/cancel', token: token);

// ---------- driver ----------
Future<List<Map<String, dynamic>>> driverJobs(String token) async {
  final r = await _call('GET', '/driver/jobs', token: token);
  return (r as List).map((e) => Map<String, dynamic>.from(e)).toList();
}

Future<Map<String, dynamic>> acceptJob(String token, String id) async =>
    Map<String, dynamic>.from(
        await _call('POST', '/driver/orders/$id/accept', token: token));

Future<Map<String, dynamic>> updateJobStatus(String token, String id, String status,
        {String? deliveryCode}) async =>
    Map<String, dynamic>.from(await _call('PATCH', '/driver/orders/$id/status',
        token: token,
        body: {'status': status, if (deliveryCode != null) 'deliveryCode': deliveryCode}));

  /// PATCH /driver/online  { "online": true }
Future<void> setOnline(String token, bool online) async {
  final res = await http
      .patch(
        Uri.parse('$baseUrl/driver/online'),
        headers: _authHeaders(token),
        body: jsonEncode({'online': online}),
      )
      .timeout(const Duration(seconds: 15));
  _ensureOk(res);
}

/// PATCH /driver/location  { "lat": 9.0765, "lng": 7.3986 }
Future<void> updateLocation(String token, double lat, double lng) async {
  final res = await http
      .patch(
        Uri.parse('$baseUrl/driver/location'),
        headers: _authHeaders(token),
        body: jsonEncode({'lat': lat, 'lng': lng}),
      )
      .timeout(const Duration(seconds: 15));
  _ensureOk(res);
}
 

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    //Get.offAllNamed("/login");
    Get.to(const LoginScreen());
  }

}