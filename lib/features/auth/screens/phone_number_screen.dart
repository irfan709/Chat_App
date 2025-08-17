import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/core/common/widgets/button.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';

class PhoneNumberScreen extends ConsumerStatefulWidget {
  const PhoneNumberScreen({super.key});

  @override
  ConsumerState<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends ConsumerState<PhoneNumberScreen> {
  TextEditingController phoneController = TextEditingController();
  String _countryCode = "+91";

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final number = phoneController.text.trim().toString();
    final phoneNumber = '$_countryCode$number';
    ref
        .read(authControllerProvider.notifier)
        .sendOtp(
          phoneNumber: phoneNumber,
          verificationCompleted: (credential) {},
          verificationFailed: (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.toString())));
          },
          codeSent: (verificationId) {
            if (!mounted) return;
            Navigator.pushNamed(
              context,
              "/otp",
              arguments: {
                "number": number,
                "country": _countryCode,
                "verificationId": verificationId,
              },
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final size = MediaQuery.of(context).size;
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: size.height * 0.07),
              Center(
                child: Text(
                  "Enter your Phone number",
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: size.height * 0.03),
              Text("WhatsApp will need to verify your phone number"),
              SizedBox(height: 10),
              CountryCodePicker(
                onChanged: (country) {
                  setState(() {
                    _countryCode = country.dialCode!;
                  });
                },
                initialSelection: 'IN',
                favorite: ['+91', 'IN'],
                showCountryOnly: false,
                showOnlyCountryWhenClosed: false,
                alignLeft: false,
              ),
              SizedBox(height: 10),
              SizedBox(
                width: size.width * 0.75,
                child: TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    label: Text("Phone"),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
              SizedBox(height: 15),
              Text("Carrier charges may apply"),
              SizedBox(height: size.height * 0.10),
              Button(
                onTap: _sendOtp,
                width: size.width * 0.20,
                height: 40,
                text: "Next",
              ),
              SizedBox(height: 20),
              state.isLoading ? CircularProgressIndicator() : Container(),
            ],
          ),
        ),
      ),
    );
  }
}
