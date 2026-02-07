import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_user.dart';
import 'firestore_service.dart';
import 'storage_service.dart';
import 'custom_textfield.dart';

class EditProfileScreen extends StatefulWidget {
  final AppUser user;
  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  File? pickedImage;
  bool loading = false;

  final fs = FirestoreService();
  final storage = StorageService();

  @override
  void initState() {
    super.initState();
    _name.text = widget.user.name;
    _phone.text = widget.user.phone;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final x = await picker.pickImage(source: ImageSource.gallery);
      if (x != null) setState(() => pickedImage = File(x.path));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Pick image error: $e")),
      );
    }
  }

  Future<void> save() async {
    setState(() => loading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      String photoUrl = widget.user.photoUrl;
      if (pickedImage != null) {
        photoUrl = await storage.uploadProfileImage(pickedImage!, uid);
      }

      await fs.updateUser(uid, {
        "name": _name.text.trim(),
        "phone": _phone.text.trim(),
        "photoUrl": photoUrl,
      });

      if (!mounted) return;

      // ✅ IMPORTANT: return true so ProfileScreen refreshes
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            OutlinedButton.icon(
              onPressed: loading ? null : pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Change Photo"),
            ),
            const SizedBox(height: 12),

            CustomTextField(controller: _name, label: "Name"),
            const SizedBox(height: 12),

            CustomTextField(
              controller: _phone,
              label: "Phone",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            loading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: save,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
