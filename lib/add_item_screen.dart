import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geocoding/geocoding.dart'; // ✅ NEW

import 'firestore_service.dart';
import 'storage_service.dart';
import 'item_model.dart';
import 'map_picker_screen.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();

  String type = "lost";
  DateTime? selectedDate;

  double lat = 0;
  double lng = 0;
  String locationName = "Pick Location";

  File? pickedImage;
  bool loading = false;

  final fs = FirestoreService();
  final storage = StorageService();

  // PSUT colors
  static const psutBlue = Color(0xFF003A70);
  static const psutGold = Color(0xFFF4B400);

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      initialDate: selectedDate ?? now,
    );
    if (result != null) setState(() => selectedDate = result);
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: ImageSource.gallery);
      if (xfile != null) setState(() => pickedImage = File(xfile.path));
    } catch (e) {
      _snack("Pick image error: $e");
    }
  }

  // ✅ UPDATED: now shows real location name
  Future<void> pickLocation() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
    );

    if (result != null) {
      lat = result.latitude;
      lng = result.longitude;

      String placeText = "Location selected ✅";

      try {
        final placemarks = await placemarkFromCoordinates(lat, lng);

        if (placemarks.isNotEmpty) {
          final p = placemarks.first;

          final parts = [
            p.name,
            p.street,
            p.locality,
            p.administrativeArea,
            p.country,
          ].where((e) => e != null && e!.trim().isNotEmpty).toList();

          // ✅ take first 3 only to keep it short
          placeText = parts.take(3).join(", ");
        }
      } catch (e) {
        // ignore: avoid_print
        print("❌ reverse geocoding error: $e");
      }

      setState(() {
        locationName = placeText;
      });
    }
  }

  Future<void> submit() async {
    if (loading) return;

    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null) {
      _snack("Please select a date");
      return;
    }

    if (lat == 0 && lng == 0) {
      _snack("Please pick location from map");
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _snack("You must be signed in to post an item");
        return;
      }

      final uid = user.uid;
      final ownerName = user.displayName ?? user.email ?? "PSUT User";

      String imageUrl = "";
      if (pickedImage != null) {
        imageUrl = await storage.uploadItemImage(pickedImage!, uid);
      }

      final item = ItemModel(
        id: "",
        title: _title.text.trim(),
        description: _desc.text.trim(),
        type: type,
        status: "open",
        imageUrl: imageUrl,
        ownerId: uid,
        ownerName: ownerName,
        date: selectedDate!,
        locationName: locationName,
        lat: lat,
        lng: lng,
        createdAt: DateTime.now(),
      );

      await fs.addItem(item);

      if (!mounted) return;
      _snack("Item posted successfully ✅");
      Navigator.pop(context, true);
    } catch (e) {
      _snack("Error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _actionChip({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: psutBlue.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: psutBlue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText = selectedDate == null
        ? "Choose date"
        : DateFormat("yyyy-MM-dd").format(selectedDate!);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Modern header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    psutBlue,
                    psutBlue.withOpacity(0.92),
                    psutBlue.withOpacity(0.82),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Post Item",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Princess Sumaya University • Lost & Found",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            // ✅ Form
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // ✅ Lost/Found segmented
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => type = "lost"),
                              child: Container(
                                padding:
                                const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: type == "lost"
                                      ? psutBlue.withOpacity(0.12)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  "Lost",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: type == "lost"
                                        ? psutBlue
                                        : Colors.black54,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => type = "found"),
                              child: Container(
                                padding:
                                const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: type == "found"
                                      ? psutBlue.withOpacity(0.12)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  "Found",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: type == "found"
                                        ? psutBlue
                                        : Colors.black54,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ✅ Title
                    TextFormField(
                      controller: _title,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? "Title required"
                          : null,
                      decoration: InputDecoration(
                        labelText: "Title",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ✅ Description
                    TextFormField(
                      controller: _desc,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? "Description required"
                          : null,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: "Description",
                        alignLabelWithHint: true,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    _actionChip(
                      icon: Icons.calendar_today,
                      title: "Date",
                      subtitle: dateText,
                      onTap: pickDate,
                    ),

                    const SizedBox(height: 12),

                    _actionChip(
                      icon: Icons.place,
                      title: "Location",
                      subtitle: locationName,
                      onTap: pickLocation,
                    ),

                    const SizedBox(height: 12),

                    _actionChip(
                      icon: Icons.photo_library,
                      title: "Photo",
                      subtitle: pickedImage == null
                          ? "Add optional photo"
                          : "Photo selected ✅",
                      onTap: pickImage,
                    ),

                    const SizedBox(height: 12),

                    // ✅ image preview
                    if (pickedImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          pickedImage!,
                          height: 210,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ✅ Sticky bottom button
            SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: psutGold,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text(
                      "Post Item",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
