/// Used by the mobile implementation only.
/// Run with: flutter run --dart-define=GOOGLE_API_KEY=your_key
const String kGoogleApiKey = String.fromEnvironment('GOOGLE_API_KEY');

class TripEstimate {
  const TripEstimate({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
  });

  final int distanceMeters;
  final int durationSeconds;
  final String distanceText;
  final String durationText;

  double get km => distanceMeters / 1000;
  double get minutes => durationSeconds / 60;
}

class DistanceMatrixException implements Exception {
  DistanceMatrixException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// `rows` has the same shape from the REST API and the JavaScript API.
List<TripEstimate?> parseDistanceRows(List rows) {
  return rows.map<TripEstimate?>((row) {
    final el = (row['elements'] as List).first as Map<String, dynamic>;
    if (el['status'] != 'OK') return null;
    final distance = el['distance'] as Map<String, dynamic>;
    final duration =
        (el['duration_in_traffic'] ?? el['duration']) as Map<String, dynamic>;
    return TripEstimate(
      distanceMeters: (distance['value'] as num).toInt(),
      durationSeconds: (duration['value'] as num).toInt(),
      distanceText: distance['text'] as String,
      durationText: duration['text'] as String,
    );
  }).toList();
}