import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng selected = const LatLng(32.0160, 35.8750); // PSUT approx
  Marker? marker;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pick Location"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, selected);
            },
            child: const Text("SAVE"),
          )
        ],
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: selected, zoom: 16),
        onTap: (pos) {
          setState(() {
            selected = pos;
            marker = Marker(
              markerId: const MarkerId("picked"),
              position: pos,
            );
          });
        },
        markers: marker == null ? {} : {marker!},
      ),
    );
  }
}
