import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String location = "Press button to get location";
  String city = "";
  Position? currentPosition;
  StreamSubscription<Position>? positionSubscription;
  bool isTracking = false;

  /// 📍 Get Current Location
  Future<void> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        location = "Location services are OFF. Please enable them.";
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          location =
              "Location permission denied. Please allow location access.";
        });
        return;
      }
    }

    Position position =
        await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    currentPosition = position;

    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);

    if (!mounted) return;
    setState(() {
      location = "Lat: ${position.latitude}\nLng: ${position.longitude}";
      city = "${placemarks[0].locality}, ${placemarks[0].country}";
    });
  }

  /// 🔄 Start Live Tracking
  void startLiveTracking() {
    if (isTracking) return; // prevent multiple listeners
    isTracking = true;

    positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) async {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (!mounted) return;
      setState(() {
        currentPosition = position;
        location = "Lat: ${position.latitude}\nLng: ${position.longitude}";
        city = "${placemarks[0].locality}, ${placemarks[0].country}";
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Live tracking started")),
    );
  }

  /// 🛑 Stop Live Tracking
  void stopLiveTracking() {
    positionSubscription?.cancel();
    positionSubscription = null;
    isTracking = false;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Live tracking stopped")),
    );
  }

  /// 🗺️ Open in Google Maps
  void openMap() async {
    if (currentPosition == null) return;

    final Uri url = Uri.parse(
        "https://www.google.com/maps/search/?api=1&query=${currentPosition!.latitude},${currentPosition!.longitude}");

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open Google Maps")),
      );
    }
  }

  /// 📦 Delivery Step Widget
  Widget buildStep(String text, bool done) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: done ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 10),
        Text(text),
      ],
    );
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Track Order"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              // 📦 PRODUCT CARD
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: Image.network(
                      "https://cdn-icons-png.flaticon.com/512/892/892458.png",
                      height: 50),
                  title: const Text("Running Shoes"),
                  subtitle: const Text("Order ID: #12345"),
                  trailing: const Text(
                    "On the way",
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🚚 TRACKING TIMELINE
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Delivery Status",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      buildStep("Order Placed", true),
                      buildStep("Shipped", true),
                      buildStep("Out for Delivery", false),
                      buildStep("Delivered", false),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 📍 LOCATION CARD
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.location_on, size: 40, color: Colors.red),
                      const SizedBox(height: 10),
                      const Text(
                        "Your Location",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(location, textAlign: TextAlign.center),
                      const SizedBox(height: 5),
                      Text(
                        city,
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🔘 BUTTONS
              ElevatedButton.icon(
                onPressed: getLocation,
                icon: const Icon(Icons.my_location),
                label: const Text("Get Location"),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: openMap,
                icon: const Icon(Icons.map),
                label: const Text("Open in Google Maps"),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: startLiveTracking,
                icon: const Icon(Icons.sync),
                label: const Text("Start Live Tracking"),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: stopLiveTracking,
                icon: const Icon(Icons.stop),
                label: const Text("Stop Live Tracking"),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
              ),
              const SizedBox(height: 10),
              Text(
                isTracking ? "Live Tracking Active..." : "Live Tracking Stopped",
                style: TextStyle(color: isTracking ? Colors.green : Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}