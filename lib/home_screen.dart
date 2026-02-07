import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'lost_tab.dart';
import 'found_tab.dart';
import 'add_item_screen.dart';
import 'chats_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int navIndex = 0;

  Future<void> openAddItem() async {
    final posted = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddItemScreen()),
    );

    if (posted == true && mounted) {
      // ✅ show success message in HomeScreen (SAFE)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Item posted successfully ✅")),
      );

      // ✅ go back to home tab
      setState(() => navIndex = 0);
    } else {
      // ✅ if user cancels, also go back to home tab
      setState(() => navIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget page;
    if (navIndex == 0) {
      page = const _HomeTabs();
    } else if (navIndex == 2) {
      page = const ChatsListScreen();
    } else {
      page = const ProfileScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("PSUT Lost & Found"),
        actions: [
          IconButton(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex,
        onDestinationSelected: (i) async {
          // ✅ intercept "Post"
          if (i == 1) {
            await openAddItem();
            return;
          }
          setState(() => navIndex = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Home"),
          NavigationDestination(icon: Icon(Icons.add_box), label: "Post"),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: "Chat"),
          NavigationDestination(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}

class _HomeTabs extends StatelessWidget {
  const _HomeTabs();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: const [
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: TabBar(
              tabs: [
                Tab(text: "Lost Items"),
                Tab(text: "Found Items"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                LostTab(),
                FoundTab(),
              ],
            ),
          )
        ],
      ),
    );
  }
}
