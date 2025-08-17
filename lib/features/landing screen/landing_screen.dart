import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp_clone/core/common/widgets/button.dart';
import 'package:whatsapp_clone/features/auth/screens/phone_number_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: size.height * 0.05),
              Center(
                child: Text(
                  "Welcome to WhatsApp",
                  style: GoogleFonts.roboto(
                    textStyle: Theme.of(context).textTheme.bodyLarge,
                    fontSize: 30,
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.07),
              Image.asset('assets/landing.png'),
              SizedBox(height: size.height * 0.05),
              Text('Read our privacy policy Tap "Agree and Continue" to'),
              Text("accept the Terms of Service"),
              SizedBox(height: 50),
              Button(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PhoneNumberScreen(),
                    ),
                  );
                },
                width: size.width * 0.70,
                height: 40.0,
                text: "Agree and Continue",
              ),
              SizedBox(height: size.height * 0.10),
              Text("from", style: TextStyle(color: Colors.grey.shade700)),
              Text(
                "Meta",
                style: GoogleFonts.roboto(
                  textStyle: Theme.of(context).textTheme.headlineLarge,
                  fontSize: 25,
                  letterSpacing: 1.5,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
