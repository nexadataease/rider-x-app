import 'dart:async';
import 'dart:math' as math;
import 'package:dipsatch/assistant/assistant.dart';
import 'package:dipsatch/controller/appController.dart';
import 'package:dipsatch/services/distance_matrix_models.dart';
import 'package:dipsatch/services/distance_matrix_service_io.dart'
    if (dart.library.js_interop) 'package:dipsatch/services/distance_matrix_service_web.dart';
import 'package:dipsatch/services/fare_calculator.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show TextEditingController;
import 'package:url_launcher/url_launcher.dart';


enum RequestStage { idle, creating, awaitingPayment, searching, assigned }

class DashboardController extends GetxController {
  final _matrix = DistanceMatrixService();
  GoogleMapController? map;

  static const LatLng abuja = LatLng(9.0765, 7.3986);
final searching = false.obs;
final pulse = 0.0.obs; // 0..1 phase of the ripple animation
Timer? _pulseTimer;
final Stopwatch _sw = Stopwatch();
  final myLocation = Rxn<LatLng>();
  final destination = Rxn<LatLng>();
  final estimate = Rxn<TripEstimate>();
  final selectedVehicle = VehicleType.bike.obs;
  final loading = false.obs;
  final error = ''.obs;
  final isOnline = false.obs; // for rider / truck roles
  final _api = RiderXApi();
final togglingOnline = false.obs;
StreamSubscription<Position>? _posSub;
Timer? _heartbeat;
DateTime _lastSent = DateTime.fromMillisecondsSinceEpoch(0);
bool _sending = false;

String get _token => Get.find<AppController>().token.value;

  @override
  void onInit() {
    super.onInit();
    locate();
  }


  /// Called by the Online/Offline switch.
Future<void> setOnline(bool value) async {
  if (togglingOnline.value) return;
  togglingOnline.value = true;
  error.value = '';

  try {
    if (value) {
      // The driver needs a position on the server before appearing online.
      if (myLocation.value == null) await locate();
      final me = myLocation.value;
      if (me == null) return; // locate() already set the error message

      await _api.updateLocation(_token, me.latitude, me.longitude);
      await _api.setOnline(_token, true);
      isOnline.value = true;
      _startLocationUpdates();
      _startJobPolling();
    } else {
      // Only stop streaming once the server confirms we are offline.
      await _api.setOnline(_token, false);
      _stopLocationUpdates();
      _stopJobPolling();
      isOnline.value = false;
    }
  } catch (e) {
    error.value = e.toString().replaceAll('Exception: ', '');
  } finally {
    togglingOnline.value = false;
  }
}

void _startLocationUpdates() {
  _stopLocationUpdates();

  _posSub = Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 25, // metres moved before a new fix is delivered
    ),
  ).listen(
    _onPosition,
    onError: (_) => error.value = 'Lost GPS signal.',
  );

  // Heartbeat: a stationary driver sends no GPS fixes, so re-send every 30s.
  // This lets the server treat drivers with old locations as offline.
  _heartbeat = Timer.periodic(const Duration(seconds: 30), (_) {
    final me = myLocation.value;
    if (me != null) _sendLocation(me);
  });
}

void _stopLocationUpdates() {
  _posSub?.cancel();
  _posSub = null;
  _heartbeat?.cancel();
  _heartbeat = null;
}

void _onPosition(Position p) {
  final here = LatLng(p.latitude, p.longitude);
  myLocation.value = here;
  map?.animateCamera(CameraUpdate.newLatLng(here));

  // At most one request every 5 seconds.
  final now = DateTime.now();
  if (now.difference(_lastSent) < const Duration(seconds: 5)) return;
  _lastSent = now;
  _sendLocation(here);
}

Future<void> _sendLocation(LatLng p) async {
  if (_sending) return;
  _sending = true;
  try {
    await _api.updateLocation(_token, p.latitude, p.longitude);
  } catch (e) {
    // Ignore a single failed update; the next fix or heartbeat retries.
    // But if the token expired, tell the driver.
    if (e.toString().contains('Session expired')) {
      error.value = 'Session expired. Please log in again.';
    }
  } finally {
    _sending = false;
  }
}

  

// ---- customer request ----
final stage = RequestStage.idle.obs;
final packageCtrl = TextEditingController();
final phoneCtrl = TextEditingController();
final orderPrice = 0.obs;
final orderStatus = ''.obs;
String? _orderId, _payUrl, _payRef;
Timer? _reqTimer;

bool get busy => stage.value != RequestStage.idle;

// ---- driver jobs ----
final jobs = <Map<String, dynamic>>[].obs;
final activeJob = Rxn<Map<String, dynamic>>();
final acceptingId = ''.obs;
final deliveryCodeCtrl = TextEditingController();
Timer? _jobsTimer;
static const _flow = [
  'assigned', 'arrived_pickup', 'picked_up', 'in_transit', 'arrived_dropoff', 'delivered'
];


String _clean(Object e) => e.toString().replaceAll('Exception: ', '');

// ===================== CUSTOMER =====================
Future<void> requestDelivery() async {
  final me = myLocation.value, to = destination.value;
  if (me == null || to == null || estimate.value == null) return;

  final desc = packageCtrl.text.trim();
  final phone = phoneCtrl.text.trim();
  if (desc.isEmpty || phone.length < 10) {
    error.value = 'Enter what you are sending and the recipient phone number.';
    return;
  }

  error.value = '';
  stage.value = RequestStage.creating;
  try {
    final order = await _api.createOrder(
      _token,
      vehicleType: selectedVehicle.value.backendValue,
      packageDescription: desc,
      recipientPhone: phone,
      pickup: {'lat': me.latitude, 'lng': me.longitude, 'address': 'Current location'},
      dropoff: {'lat': to.latitude, 'lng': to.longitude, 'address': 'Dropped pin'},
    );
    _orderId = order['_id'].toString();
    orderPrice.value = (order['price'] as num).toInt();

    final pay = await _api.payOrder(_token, _orderId!);
    _payUrl = pay['authorization_url'].toString();
    _payRef = pay['reference'].toString();
    stage.value = RequestStage.awaitingPayment;

    // Browsers block pop-ups opened after a network call, so on web the
    // customer taps the "Open payment page" button instead.
    if (!kIsWeb) openPaymentPage();

    _reqTimer?.cancel();
    _reqTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkPayment());
  } catch (e) {
    error.value = _clean(e);
    resetRequest();
  }
}

Future<void> openPaymentPage() async {
  final url = _payUrl;
  if (url == null) return;
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

Future<void> _checkPayment() async {
  final ref = _payRef;
  if (ref == null || stage.value != RequestStage.awaitingPayment) return;
  if (!await _api.verifyPayment(ref)) return;

  // Paid: the backend has set the order to "searching" and notified drivers.
  _reqTimer?.cancel();
  stage.value = RequestStage.searching;
  _startPulse();
  _reqTimer = Timer.periodic(const Duration(seconds: 4), (_) => _checkOrder());
}

Future<void> _checkOrder() async {
  final id = _orderId;
  if (id == null) return;
  try {
    final o = await _api.getOrder(_token, id);
    final status = o['status'].toString();
    if (status == 'searching' || status == 'pending_payment') return;

    _stopPulse();
    orderStatus.value = status;
    if (status == 'cancelled') {
      error.value = 'The order was cancelled.';
      resetRequest();
      return;
    }
    stage.value = RequestStage.assigned;
    if (status == 'delivered') _reqTimer?.cancel();
  } catch (_) {/* retry on next tick */}
}

/// The backend only lets customers cancel before payment.
Future<void> cancelRequest() async {
  final id = _orderId;
  try {
    if (id != null && stage.value == RequestStage.awaitingPayment) {
      await _api.cancelOrder(_token, id);
    }
  } catch (_) {}
  resetRequest();
}

void resetRequest() {
  _reqTimer?.cancel();
  _stopPulse();
  stage.value = RequestStage.idle;
  _orderId = _payUrl = _payRef = null;
  orderStatus.value = '';
}

void _startPulse() {
  final me = myLocation.value;
  if (me == null) return;
  searching.value = true;
  map?.animateCamera(CameraUpdate.newLatLngZoom(me, 16));
  _sw
    ..reset()
    ..start();
  _pulseTimer?.cancel();
  _pulseTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
    pulse.value = (_sw.elapsedMilliseconds % 2400) / 2400;
  });
}

void _stopPulse() {
  _pulseTimer?.cancel();
  _sw.stop();
  searching.value = false;
  pulse.value = 0;
}

// ===================== DRIVER =====================
void _startJobPolling() {
  _stopJobPolling();
  _loadJobs();
  _jobsTimer = Timer.periodic(const Duration(seconds: 5), (_) => _loadJobs());
}

void _stopJobPolling() {
  _jobsTimer?.cancel();
  _jobsTimer = null;
  jobs.clear();
}

Future<void> _loadJobs() async {
  if (activeJob.value != null) return; // busy with a delivery
  try {
    jobs.assignAll(await _api.driverJobs(_token));
  } catch (e) {
    if (e.toString().contains('Session expired')) error.value = _clean(e);
  }
}

Future<void> acceptJob(String id) async {
  if (acceptingId.value.isNotEmpty) return;
  acceptingId.value = id;
  error.value = '';
  try {
    activeJob.value = await _api.acceptJob(_token, id);
    jobs.clear();
  } catch (e) {
    error.value = _clean(e); // e.g. another driver took it
    _loadJobs();
  } finally {
    acceptingId.value = '';
  }
}

String? get nextStatus {
  final i = _flow.indexOf('${activeJob.value?['status']}');
  return (i >= 0 && i < _flow.length - 1) ? _flow[i + 1] : null;
}

Future<void> advanceJob() async {
  final job = activeJob.value, next = nextStatus;
  if (job == null || next == null) return;
  error.value = '';
  try {
    final updated = await _api.updateJobStatus(
      _token, job['_id'].toString(), next,
      deliveryCode: next == 'delivered' ? deliveryCodeCtrl.text.trim() : null,
    );
    if (next == 'delivered') {
      activeJob.value = null;
      deliveryCodeCtrl.clear();
      _loadJobs();
    } else {
      activeJob.value = updated;
    }
  } catch (e) {
    error.value = _clean(e); // e.g. "Wrong delivery code"
  }
}

  void onMapCreated(GoogleMapController c) {
    map = c;
    final me = myLocation.value;
    if (me != null) map!.animateCamera(CameraUpdate.newLatLngZoom(me, 15));
  }

  Future<void> locate() async {
    error.value = '';
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        error.value = 'Turn on your phone location.';
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        error.value = 'Location permission is needed to set your pickup point.';
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      myLocation.value = LatLng(pos.latitude, pos.longitude);
      map?.animateCamera(CameraUpdate.newLatLngZoom(myLocation.value!, 15));
    } catch (_) {
      error.value = 'Could not get your location.';
    }
  }

  Future<void> setDestination(LatLng point) async {
    destination.value = point;
    await _refreshEstimate();
  }

  void clearTrip() {
    destination.value = null;
    estimate.value = null;
    error.value = '';
  }

  Future<void> _refreshEstimate() async {
    final from = myLocation.value;
    final to = destination.value;
    if (from == null || to == null) {
      if (from == null) error.value = 'Waiting for your location...';
      return;
    }
    loading.value = true;
    error.value = '';
    estimate.value = null;
    try {
      estimate.value = await _matrix.estimate(from, to);
      _fit(from, to);
    } on DistanceMatrixException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Could not calculate the trip. Check your connection.';
    } finally {
      loading.value = false;
    }
  }

  /// Call inside an Obx after reading estimate.value.
  int? fareFor(VehicleType v) {
    final e = estimate.value;
    if (e == null) return null;
    return FareCalculator.calculate(v, km: e.km, minutes: e.minutes);
  }

  void _fit(LatLng a, LatLng b) {
    final bounds = LatLngBounds(
      southwest: LatLng(math.min(a.latitude, b.latitude),
          math.min(a.longitude, b.longitude)),
      northeast: LatLng(math.max(a.latitude, b.latitude),
          math.max(a.longitude, b.longitude)),
    );
    map?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 90));
  }

  @override
  void onClose() {
    _reqTimer?.cancel();
_stopJobPolling();
    _stopLocationUpdates();
    map?.dispose();
    super.onClose();
  }
}