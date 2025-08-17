import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:whatsapp_clone/features/home/controller/contacts_controller.dart';
import '../../../core/common/utils/app_utils.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  List<Contact> _contacts = [];

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<PermissionResult> _checkPermissionStatus() async {
    PermissionStatus status = await Permission.contacts.status;

    if (status.isPermanentlyDenied) {
      return PermissionResult.deniedPermanently;
    }

    if (!status.isGranted) {
      status = await Permission.contacts.request();

      if (!status.isGranted) {
        return PermissionResult.deniedTemporarily;
      }
    }

    return PermissionResult.granted;
  }

  Future<void> _checkPermission() async {
    final result = await _checkPermissionStatus();

    if (!mounted) return;

    switch (result) {
      case PermissionResult.granted:
        _fetchContacts();
        break;
      case PermissionResult.deniedPermanently:
        _showPermissionDialog();
        break;
      case PermissionResult.deniedTemporarily:
        _showPermissionSnackbar();
        break;
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Permission Required"),
            content: const Text(
              "Contact access is permanently denied. Please enable it in settings.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  openAppSettings();
                  Navigator.pop(context);
                },
                child: const Text("Open Settings"),
              ),
            ],
          ),
    );
  }

  void _showPermissionSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Permission denied"),
        action: SnackBarAction(
          label: "Grant",
          onPressed: () => openAppSettings(),
        ),
      ),
    );
  }

  Future<void> _fetchContacts() async {
    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withThumbnail: false,
    );

    if (!mounted) return;

    setState(() {
      _contacts = contacts;
    });
  }

  void _handleContactTap(Contact contact) async {
    final selectedUser = await ref
        .read(contactControllerProvider)
        .selectContact(contact);

    if (!mounted) return;

    if (selectedUser != null) {
      Navigator.pushNamed(context, "/chat", arguments: selectedUser);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This contact is not on WhatsApp")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Contacts")),
      body: ListView.builder(
        itemCount: _contacts.length,
        itemBuilder: (context, index) {
          final contact = _contacts[index];
          return ListTile(
            title: Text(contact.displayName),
            subtitle:
                contact.phones.isNotEmpty
                    ? Text(contact.phones[0].normalizedNumber)
                    : const Text("No phone number"),
            onTap: () => _handleContactTap(contact),
          );
        },
      ),
    );
  }
}
