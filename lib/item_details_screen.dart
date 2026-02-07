import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; // ✅ MAP

import 'item_model.dart';
import 'firestore_service.dart';
import 'chat_service.dart';
import 'chat_screen.dart';
import 'edit_item_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  final ItemModel item;
  const ItemDetailsScreen({super.key, required this.item});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final fs = FirestoreService();
  final chatService = ChatService();

  Future<ItemModel?>? _itemFuture;

  @override
  void initState() {
    super.initState();
    _itemFuture = fs.getItem(widget.item.id);
  }

  void _refresh() {
    setState(() {
      _itemFuture = fs.getItem(widget.item.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ItemModel?>(
      future: _itemFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ If item exists use it, otherwise use passed item
        final item = snap.data ?? widget.item;

        final uid = FirebaseAuth.instance.currentUser?.uid;
        final isOwner = uid != null && uid == item.ownerId;

        final hasLocation = item.lat != 0 && item.lng != 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Item Details"),
            actions: [
              if (isOwner)
                IconButton(
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditItemScreen(item: item),
                      ),
                    );

                    if (updated == true) {
                      _refresh();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Item updated ✅")),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.edit),
                ),
              if (isOwner)
                IconButton(
                  onPressed: () async {
                    await fs.deleteItem(item.id);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Deleted ✅")),
                    );
                  },
                  icon: const Icon(Icons.delete),
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                // =======================
                // IMAGE
                // =======================
                if (item.imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.imageUrl,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.black12,
                        ),
                        child: const Center(
                          child: Icon(Icons.broken_image, size: 50),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black12,
                    ),
                    child: const Center(
                      child: Icon(Icons.image, size: 50),
                    ),
                  ),

                const SizedBox(height: 12),

                // =======================
                // MAP + PIN ✅
                // =======================
                if (hasLocation) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 220,
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(item.lat, item.lng),
                          zoom: 16,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId("itemLocation"),
                            position: LatLng(item.lat, item.lng),
                            infoWindow: InfoWindow(
                              title: item.title,
                              snippet: item.locationName,
                            ),
                          ),
                        },
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // =======================
                // TITLE
                // =======================
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // =======================
                // DESCRIPTION
                // =======================
                Text(item.description),

                const SizedBox(height: 10),

                // =======================
                // DETAILS
                // =======================
                Text("Type: ${item.type.toUpperCase()}"),
                Text("Status: ${item.status}"),

                // ✅ nicer location row
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.locationName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text("Owner: ${item.ownerName}"),

                const SizedBox(height: 20),

                // =======================
                // MESSAGE OWNER
                // =======================
                if (!isOwner)
                  ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        final user = FirebaseAuth.instance.currentUser;

                        if (user == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please login first")),
                          );
                          return;
                        }

                        final currentUid = user.uid;
                        final otherUid = item.ownerId;

                        final chatId = await chatService.startChat(
                          currentUid: currentUid,
                          otherUid: otherUid,
                          itemId: item.id,
                          itemTitle: item.title,
                          itemType: item.type,
                          itemImageUrl: item.imageUrl,
                        );

                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(chatId: chatId),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Chat error: $e")),
                        );
                      }
                    },
                    icon: const Icon(Icons.chat),
                    label: const Text("Message Owner"),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
