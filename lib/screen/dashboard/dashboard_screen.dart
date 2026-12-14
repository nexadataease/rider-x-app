// ignore_for_file: deprecated_member_use
import 'package:dipsatch/constant/colors.dart';
import 'package:dipsatch/controller/appController.dart';
import 'package:dipsatch/controller/dashboard_controller.dart';
import 'package:dipsatch/models/user_role.dart';
import 'package:dipsatch/services/fare_calculator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

final _naira = NumberFormat('#,##0');

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.put(DashboardController());
    final app = Get.find<AppController>();
    final role = UserRoleX.fromApi(app.acctType.value);
    final isCustomer = role == UserRole.customer;

    return Scaffold(
      body: Stack(
        children: [
          // ---------------- MAP ----------------
          Obx(() {
            final me = c.myLocation.value;
            final dest = c.destination.value;
            return GoogleMap(
              initialCameraPosition: CameraPosition(
                target: me ?? DashboardController.abuja,
                zoom: me == null ? 12 : 15,
              ),
              onMapCreated: c.onMapCreated,
              myLocationEnabled: me != null,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              padding: EdgeInsets.only(bottom: isCustomer ? 340 : 200),
onTap: (isCustomer && !c.busy) ? c.setDestination : null,
circles: _rippleCircles(c),
              markers: {
                if (dest != null)
                  Marker(
                    markerId: const MarkerId('dropoff'),
                    position: dest,
                    infoWindow: const InfoWindow(title: 'Drop-off'),
                  ),
              },
            );
          }),

          // ---------------- TOP BAR ----------------
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: cardColor.value,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: appShadow,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person_pin_circle,
                              color: primaryColor.value),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Hi ${app.userName.value.isEmpty ? 'there' : app.userName.value.split(' ').first} • ${role.label}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: headingColor.value,
                                fontFamily: 'sfpro',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: cardColor.value,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: c.locate,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Icon(Icons.my_location,
                            color: primaryColor.value),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ---------------- BOTTOM PANEL ----------------
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
  constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.75),
  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
  decoration: BoxDecoration(/* unchanged */),
  child: SafeArea(
    top: false,
    child: SingleChildScrollView(
      child: isCustomer
          ? _CustomerPanel(c: c)
          : _DriverPanel(c: c, role: role),
    ),
  ),
),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// CUSTOMER: pickup/drop-off, distance + time, fare per vehicle
// =====================================================================
InputDecoration _fieldDeco(String hint) => InputDecoration(
      isDense: true,
      filled: true,
      fillColor: inputFieldBackgroundColor.value,
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );

Widget _btn(String label, VoidCallback? onTap, {bool outlined = false}) {
  final shape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  final text = Text(label,
      style: TextStyle(
        color: outlined ? primaryColor.value : Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        fontFamily: 'sfpro',
      ));
  return SizedBox(
    width: double.infinity,
    height: 52,
    child: outlined
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(
                side: BorderSide(color: primaryColor.value), shape: shape),
            onPressed: onTap,
            child: text)
        : ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor.value, elevation: 0, shape: shape),
            onPressed: onTap,
            child: text),
  );
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    required this.title,
    required this.subtitle,
    this.progress = true,
    this.actions = const [],
  });
  final String title, subtitle;
  final bool progress;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                color: headingColor.value,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'sfpro')),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: labelColor.value, fontSize: 13)),
        if (progress) ...[
          const SizedBox(height: 14),
          const LinearProgressIndicator(minHeight: 3),
        ],
        for (final a in actions) ...[const SizedBox(height: 12), a],
      ],
    );
  }
}

class _CustomerPanel extends StatelessWidget {
  const _CustomerPanel({required this.c});
  final DashboardController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final vehicle = c.selectedVehicle.value;
      switch (c.stage.value) {
        case RequestStage.creating:
          return const _StatusView(
              title: 'Creating your request...', subtitle: 'Calculating your price');
        case RequestStage.awaitingPayment:
          return _StatusView(
            title: 'Complete payment',
            subtitle:
                'Pay ₦${_naira.format(c.orderPrice.value)} to start finding a ${vehicle.label}.',
            actions: [
              _btn('Open payment page', c.openPaymentPage),
              _btn('Cancel', c.cancelRequest, outlined: true),
            ],
          );
        case RequestStage.searching:
          return _StatusView(
              title: 'Finding your ${vehicle.label}...',
              subtitle: 'Looking for nearby drivers');
        case RequestStage.assigned:
          return _StatusView(
            title: 'Driver on the way',
            subtitle: 'Status: ${c.orderStatus.value.replaceAll('_', ' ')}',
            progress: false,
            actions: [_btn('Done', c.resetRequest, outlined: true)],
          );
        case RequestStage.idle:
          break;
      }

      final est = c.estimate.value;
      final dest = c.destination.value;
      final selectedFare = c.fareFor(vehicle);

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LocationRow(
            icon: Icons.my_location,
            color: Colors.blue,
            title: 'Pickup',
            value: c.myLocation.value == null
                ? 'Finding your location...'
                : 'Your current location',
          ),
          const SizedBox(height: 10),
          _LocationRow(
            icon: Icons.place,
            color: primaryColor.value,
            title: 'Drop-off',
            value: dest == null
                ? 'Tap the map to set drop-off'
                : '${dest.latitude.toStringAsFixed(5)}, ${dest.longitude.toStringAsFixed(5)}',
            trailing: dest == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: c.clearTrip),
          ),
          if (c.loading.value)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: LinearProgressIndicator(minHeight: 3),
            ),
          if (c.error.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(c.error.value,
                  style: TextStyle(color: errorTxtColor, fontSize: 12)),
            ),
          if (est != null) ...[
            const SizedBox(height: 14),
            Text('${est.distanceText}  •  ${est.durationText}',
                style: TextStyle(
                    color: headingColor.value,
                    fontFamily: 'sfpro',
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
            const SizedBox(height: 10),
            Row(
              children: VehicleType.values.map((v) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _VehicleTile(
                      type: v,
                      fare: c.fareFor(v),
                      selected: v == vehicle,
                      onTap: () => c.selectedVehicle.value = v,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
                controller: c.packageCtrl,
                decoration: _fieldDeco('What are you sending?')),
            const SizedBox(height: 8),
            TextField(
                controller: c.phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: _fieldDeco('Recipient phone number')),
          ],
          const SizedBox(height: 16),
          _btn(
            selectedFare == null
                ? 'Set a drop-off'
                : 'Request ${vehicle.label} • ~₦${_naira.format(selectedFare)}',
            est == null ? null : c.requestDelivery,
          ),
        ],
      );
    });
  }
}

// =====================================================================
// RIDER / TRUCK DRIVER: online toggle + waiting for requests
// =====================================================================
class _DriverPanel extends StatelessWidget {
  const _DriverPanel({required this.c, required this.role});
  final DashboardController c;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = c.isOnline.value;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  online ? 'You are online' : 'You are offline',
                  style: TextStyle(
                    color: headingColor.value,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'sfpro',
                  ),
                ),
              ),
             if (c.togglingOnline.value)
  const Padding(
    padding: EdgeInsets.only(right: 8),
    child: SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  ),
Switch(
  value: online,
  activeColor: primaryColor.value,
  onChanged: c.togglingOnline.value ? null : c.setOnline,
),
            ],
          ),
          const SizedBox(height: 6),
         if (online) ...[
  const SizedBox(height: 14),
  _JobsSection(c: c),
],
          if (c.error.value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(c.error.value,
                  style: TextStyle(color: errorTxtColor, fontSize: 12)),
            ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------
class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title, value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: inputFieldBackgroundColor.value,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: labelColor.value, fontSize: 11)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: headingColor.value,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({
    required this.type,
    required this.fare,
    required this.selected,
    required this.onTap,
  });

  final VehicleType type;
  final int? fare;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? primaryColor.value.withOpacity(0.08)
              : inputFieldBackgroundColor.value,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? primaryColor.value : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(type.icon,
                color: selected ? primaryColor.value : labelColor.value),
            const SizedBox(height: 4),
            Text(type.label,
                style: TextStyle(
                    color: headingColor.value,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            Text(fare == null ? '—' : '₦${_naira.format(fare)}',
                style: TextStyle(color: labelColor.value, fontSize: 12)),
          ],
        ),
      ),
    );
  }


  
}

Set<Circle> _rippleCircles(DashboardController c) {
  final me = c.myLocation.value;
  if (me == null || !c.searching.value) return <Circle>{};

  final base = c.pulse.value;
  final color = primaryColor.value;
  final circles = <Circle>{};

  // three rings, offset so a new one is always starting
  for (var i = 0; i < 3; i++) {
    final t = (base + i / 3) % 1.0;
    circles.add(Circle(
      circleId: CircleId('ripple_$i'),
      center: me,
      radius: 40 + 360 * t, // metres, grows outward
      fillColor: color.withOpacity(0.28 * (1 - t)),
      strokeColor: color.withOpacity(0.8 * (1 - t)),
      strokeWidth: 2,
    ));
  }
  return circles;
}



class _JobsSection extends StatelessWidget {
  const _JobsSection({required this.c});
  final DashboardController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.activeJob.value != null) return _ActiveJob(c: c);
      if (c.jobs.isEmpty) {
        return Text('No delivery requests yet. Stay online.',
            style: TextStyle(color: labelColor.value, fontSize: 13));
      }
      return Column(
          children: c.jobs.map((j) => _JobCard(c: c, job: j)).toList());
    });
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.c, required this.job});
  final DashboardController c;
  final Map<String, dynamic> job;

  @override
  Widget build(BuildContext context) {
    final id = job['_id'].toString();
    final price = (job['price'] as num?)?.toInt() ?? 0;
    final km = (job['distanceKm'] as num?)?.toDouble() ?? 0;
    final pickup = (job['pickup'] as Map?)?['address'] ?? 'Pickup';
    final desc = job['packageDescription'];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: inputFieldBackgroundColor.value,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('₦${_naira.format(price)} • ${km.toStringAsFixed(1)} km',
              style: TextStyle(
                  color: headingColor.value,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('Pickup: $pickup',
              style: TextStyle(color: labelColor.value, fontSize: 13)),
          if (desc != null)
            Text('Package: $desc',
                style: TextStyle(color: labelColor.value, fontSize: 13)),
          const SizedBox(height: 10),
          Obx(() => _btn(
                c.acceptingId.value == id ? 'Accepting...' : 'Accept',
                c.acceptingId.value.isEmpty ? () => c.acceptJob(id) : null,
              )),
        ],
      ),
    );
  }
}

class _ActiveJob extends StatelessWidget {
  const _ActiveJob({required this.c});
  final DashboardController c;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final job = c.activeJob.value;
      if (job == null) return const SizedBox.shrink();
      final status = '${job['status']}'.replaceAll('_', ' ');
      final pickup = (job['pickup'] as Map?)?['address'] ?? '';
      final dropoff = (job['dropoff'] as Map?)?['address'] ?? '';
      final next = c.nextStatus;

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: inputFieldBackgroundColor.value,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current delivery • $status',
                style: TextStyle(
                    color: headingColor.value,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Pickup: $pickup',
                style: TextStyle(color: labelColor.value, fontSize: 13)),
            Text('Drop-off: $dropoff',
                style: TextStyle(color: labelColor.value, fontSize: 13)),
            if (next == 'delivered') ...[
              const SizedBox(height: 10),
              TextField(
                controller: c.deliveryCodeCtrl,
                keyboardType: TextInputType.number,
                decoration: _fieldDeco('Customer delivery code'),
              ),
            ],
            if (next != null) ...[
              const SizedBox(height: 10),
              _btn('Mark: ${next.replaceAll('_', ' ')}', c.advanceJob),
            ],
          ],
        ),
      );
    });
  }
}