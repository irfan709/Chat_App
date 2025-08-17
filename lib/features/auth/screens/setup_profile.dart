import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';

import '../../../core/common/widgets/button.dart';

class SetupProfile extends ConsumerStatefulWidget {
  const SetupProfile({super.key});

  @override
  ConsumerState<SetupProfile> createState() => _SetupProfileState();
}

class _SetupProfileState extends ConsumerState<SetupProfile> {
  TextEditingController nameController = TextEditingController();
  File? _pickedImage;

  void _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _pickedImage = pickedImage != null ? File(pickedImage.path) : null;
    });
  }

  void _saveProfile() {
    final name = nameController.text.toString();
    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Name is required")));
    } else {
      ref
          .read(authControllerProvider.notifier)
          .saveUserData(name: name, profilePic: _pickedImage);
      Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final size = MediaQuery.of(context).size;

    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 80,
                  backgroundImage:
                      _pickedImage != null
                          ? FileImage(_pickedImage!)
                          : AssetImage("assets/person.png") as ImageProvider,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              SizedBox(
                width: size.width * 0.80,
                child: TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    label: Text("Name"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Button(
                onTap: _saveProfile,
                width: size.width * 0.20,
                height: 40,
                text: "Next",
              ),
              SizedBox(height: 10),
              state.isLoading ? const CircularProgressIndicator() : Container(),
            ],
          ),
        ),
      ),
    );
  }
}
