import 'package:flutter/material.dart';
import 'firestore_service.dart';
import 'item_card.dart';
import 'item_details_screen.dart';

class FoundTab extends StatelessWidget {
  const FoundTab({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return StreamBuilder(
      stream: fs.itemsStream("found"),
      builder: (context, snapshot) {

        // ✅ show errors
        if (snapshot.hasError) {
          return Center(
            child: Text("Error: ${snapshot.error}"),
          );
        }

        // ✅ loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = snapshot.data ?? [];

        if (items.isEmpty) {
          return const Center(child: Text("No found items yet."));
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => ItemCard(
            item: items[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ItemDetailsScreen(item: items[i]),
              ),
            ),
          ),
        );
      },
    );
  }
}
