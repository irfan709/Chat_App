import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';
import 'package:whatsapp_clone/features/home/screens/home_chat_lists.dart';
import 'package:whatsapp_clone/features/settings/widgets/broadcast_screen.dart';
import 'package:whatsapp_clone/features/settings/widgets/gropus_screen.dart';
import 'package:whatsapp_clone/features/settings/widgets/linked_devices_screen.dart';
import 'package:whatsapp_clone/features/settings/widgets/settings_screen.dart';
import 'package:whatsapp_clone/features/settings/widgets/starred_messages_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController tabController;
  int tabIndex = 0;
  bool isNavigatingFromMenu = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    tabController = TabController(length: 3, vsync: this, initialIndex: 0);
    tabController.addListener(() {
      setState(() {
        tabIndex = tabController.index;
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.resumed:
        ref.read(authControllerProvider.notifier).setOnlineStatus(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        ref.read(authControllerProvider.notifier).setOnlineStatus(false);
        break;
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _popupMenuSelected(int value) async {
    setState(() {
      isNavigatingFromMenu = true;
    });

    Widget? page;

    switch (value) {
      case 0:
        page = GroupsScreen();
        break;
      case 1:
        page = BroadcastScreen();
        break;
      case 2:
        page = LinkedDevicesScreen();
        break;
      case 3:
        page = StarredMessagesScreen();
        break;
      case 4:
        page = SettingsScreen();
        break;
    }

    if (page != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => page!),
      );
    }

    if (!mounted) return;

    setState(() {
      isNavigatingFromMenu = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "WhatsApp",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Colors.green,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: Icon(Icons.camera_alt)),
          PopupMenuButton(
            onSelected: _popupMenuSelected,
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: 0, child: Text("New Group")),
                  PopupMenuItem(value: 1, child: Text("New Broadcast")),
                  PopupMenuItem(value: 2, child: Text("Linked Devices")),
                  PopupMenuItem(value: 3, child: Text("Starred Messages")),
                  PopupMenuItem(value: 4, child: Text("Settings")),
                ],
          ),
        ],
        bottom:
            !isNavigatingFromMenu
                ? TabBar(
                  controller: tabController,
                  indicatorColor: Colors.green,
                  indicatorWeight: 4,
                  tabs: [
                    Tab(text: "CHAT"),
                    Tab(text: "STATUS"),
                    Tab(text: "CALL"),
                  ],
                )
                : null,
      ),
      body:
          isNavigatingFromMenu
              ? SizedBox.shrink()
              : TabBarView(
                controller: tabController,
                children: [
                  HomeChatLists(),
                  Center(child: Text("Status")),
                  Center(child: Text("Call")),
                ],
              ),
      floatingActionButton:
          tabIndex == 0
              ? FloatingActionButton(
                backgroundColor: Colors.green,
                onPressed: () {
                  Navigator.pushNamed(context, "/contacts");
                },
                child: Icon(Icons.message),
              )
              : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
