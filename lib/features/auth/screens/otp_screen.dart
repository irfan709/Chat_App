import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';
import 'package:whatsapp_clone/core/common/widgets/button.dart';
import 'package:whatsapp_clone/features/auth/controller/auth_controller.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String number;
  final String country;
  final String verificationId;

  const OtpScreen({
    super.key,
    required this.number,
    required this.country,
    required this.verificationId,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String smsCode = "";

  void _verifyOtp() {
    ref
        .read(authControllerProvider.notifier)
        .verifyOtp(
          verificationId: widget.verificationId,
          smsCode: smsCode,
          onSuccess: (user) {
            if (!mounted) return;
            Navigator.pushNamed(context, "/profile");
          },
          onError: (error) {
            if (!mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.toString())));
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Enter Otp Code",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              "Code has been sent to ${widget.country}${widget.number}",
            ),
          ),
          SizedBox(height: 20),
          Pinput(
            length: 6,
            onChanged: (value) {
              setState(() {
                smsCode = value;
              });
            },
            onSubmitted: (value) {},
          ),
          SizedBox(height: size.height * 0.05),
          Button(
            onTap: _verifyOtp,
            width: size.width * 0.20,
            height: 40,
            text: "Next",
          ),
          SizedBox(height: 20),
          state.isLoading ? CircularProgressIndicator() : Container(),
        ],
      ),
    );
  }
}
