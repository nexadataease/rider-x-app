import 'dart:convert';

import 'package:dipsatch/services/distance_matrix_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;


class DistanceMatrixService {
  static const _endpoint =
      'https://maps.googleapis.com/maps/api/distancematrix/json';

  Future<TripEstimate> estimate(LatLng origin, LatLng destination) async {
    final r = (await estimateMany([origin], destination)).first;
    if (r == null) {
      throw DistanceMatrixException('No driving route found for these points.');
    }
    return r;
  }

  Future<List<TripEstimate?>> estimateMany(
    List<LatLng> origins,
    LatLng destination,
  ) async {
    if (kGoogleApiKey.isEmpty) {
      throw DistanceMatrixException(
          'Missing GOOGLE_API_KEY. Run with --dart-define=GOOGLE_API_KEY=...');
    }

    final uri = Uri.parse(_endpoint).replace(queryParameters: {
      'origins': origins.map((o) => '${o.latitude},${o.longitude}').join('|'),
      'destinations': '${destination.latitude},${destination.longitude}',
      'mode': 'driving',
      'departure_time': 'now',
      'units': 'metric',
      'key': kGoogleApiKey,
    });

    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw DistanceMatrixException('Server error (${res.statusCode}).');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (body['status'] != 'OK') {
      throw DistanceMatrixException(
          (body['error_message'] ?? body['status']).toString());
    }
    return parseDistanceRows(body['rows'] as List);
  }
}