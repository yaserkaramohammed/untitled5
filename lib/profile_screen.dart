import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_service.dart';
import 'app_user.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final fs = FirestoreService();
  late final String uid;

  Future<AppUser?>? _userFuture;

  // ✅ PSUT Colors
  static const psutBlue = Color(0xFF003A70);
  static const psutGold = Color(0xFFF4B400);

  @override
  void initState() {
    super.initState();
    uid = FirebaseAuth.instance.currentUser!.uid;
    _userFuture = fs.getUser(uid);
  }

  void _refresh() {
    setState(() {
      _userFuture = fs.getUser(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _userFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = snap.data;
        if (user == null) {
          return const Center(child: Text("Profile not found."));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              children: [
                Text("My Profile", style: TextStyle(fontSize: 16)),
                Text(
                  "Princess Sumaya University",
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ✅ Profile header card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundColor: psutBlue.withOpacity(0.15),
                          backgroundImage: user.photoUrl.isEmpty
                              ? null
                              : NetworkImage(user.photoUrl),
                          child: user.photoUrl.isEmpty
                              ? const Icon(Icons.person,
                              size: 42, color: psutBlue)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ✅ Details card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.phone, color: psutBlue),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                user.phone.isEmpty ? "No phone" : user.phone,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(color: Colors.grey.shade300),
                        const SizedBox(height: 10),
                        Row(
                          children: const [
                            Icon(Icons.verified, color: psutGold),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "PSUT Lost & Found Member",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ✅ Edit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(user: user),
                        ),
                      );

                      if (updated == true) {
                        _refresh();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Profile updated ✅")),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit Profile"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
