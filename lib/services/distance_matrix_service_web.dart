import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:dipsatch/services/distance_matrix_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


@JS('google.maps.LatLng')
extension type _JsLatLng._(JSObject _) implements JSObject {
  external factory _JsLatLng(num lat, num lng);
}

extension type _JsRequest._(JSObject _) implements JSObject {
  external factory _JsRequest({
    JSArray<_JsLatLng> origins,
    JSArray<_JsLatLng> destinations,
    String travelMode,
  });
}

@JS('google.maps.DistanceMatrixService')
extension type _JsMatrixService._(JSObject _) implements JSObject {
  external factory _JsMatrixService();
  external void getDistanceMatrix(_JsRequest request, JSFunction callback);
}

@JS('JSON.stringify')
external JSString _jsonStringify(JSAny? value);

class DistanceMatrixService {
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
  ) {
    final completer = Completer<List<TripEstimate?>>();

    try {
      final service = _JsMatrixService();
      final request = _JsRequest(
        origins: [for (final o in origins) _JsLatLng(o.latitude, o.longitude)]
            .toJS,
        destinations: [_JsLatLng(destination.latitude, destination.longitude)]
            .toJS,
        travelMode: 'DRIVING',
      );

      final callback = ((JSAny? response, JSAny? status) {
        final s = status.dartify() as String?;
        if (s != 'OK') {
          completer.completeError(DistanceMatrixException(_friendly(s)));
          return;
        }
        try {
          final decoded = jsonDecode(_jsonStringify(response).toDart)
              as Map<String, dynamic>;
          completer.complete(parseDistanceRows(decoded['rows'] as List));
        } catch (_) {
          completer.completeError(
              DistanceMatrixException('Could not read the distance response.'));
        }
      }).toJS;

      service.getDistanceMatrix(request, callback);
    } catch (_) {
      completer.completeError(DistanceMatrixException(
          'Google Maps did not load. Check web/config.js and your key.'));
    }

    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw DistanceMatrixException('Request timed out.'),
    );
  }

  String _friendly(String? s) => switch (s) {
        'REQUEST_DENIED' =>
          'Maps key rejected. Enable Maps JavaScript API + Distance Matrix API and check referrer restrictions.',
        'OVER_QUERY_LIMIT' => 'Too many requests. Try again shortly.',
        'INVALID_REQUEST' => 'Invalid trip request.',
        _ => 'Could not calculate the trip ($s).',
      };
}