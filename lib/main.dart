import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(MapApp());
}

class MapApp extends StatelessWidget {
  const MapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: MapScreen());
  }
}

class MapScreen extends StatefulWidget {
  MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;

  @override
  void initState() {
    super.initState();
    gotoCurrentPosition();
  }

  Set<Marker> markers = {
    // Marker(
    //   markerId: MarkerId('start'),
    //   position: LatLng(15.987246, 120.573465),
    //   infoWindow: InfoWindow(title: 'PSU'),
    // ),
    // Marker(
    //   markerId: MarkerId('manantan'),
    //   position: LatLng(15.981267913772923, 120.57167734485337),
    // ),
  };

  void zoomToPosition(LatLng position) {
    //zoom
    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 16),
      ),
    );
  }

  void markPosition(LatLng position) {
    markers.add(
      Marker(
        markerId: MarkerId('${position.latitude} ${position.longitude}'),
        position: position,
      ),
    );
    setState(() {});
  }

  void gotoCurrentPosition() async {
    if (!await checkServiceAndPermission()) return;
    // Geolocator.getCurrentPosition();
    Geolocator.getPositionStream().listen((position) {
      print(position);
      zoomToPosition(LatLng(position.latitude, position.longitude));
      markers.clear();
      markPosition(LatLng(position.latitude, position.longitude));
    });
  }

  Future<bool> checkServiceAndPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GoogleMap(
          onMapCreated: (controller) {
            mapController = controller;
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(15.987246, 120.573465),
            zoom: 15,
          ),
          mapType: MapType.hybrid,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: false,
          zoomGesturesEnabled: true,
          markers: markers,
          onTap: (position) {
            print(position);
            zoomToPosition(position);
            markPosition(position);
            setState(() {});
          },
        ),
      ),
    );
  }
}
