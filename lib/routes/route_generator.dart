import 'package:flutter/material.dart';
import 'package:whatsapp_clone/core/common/widgets/error_page.dart';
import 'package:whatsapp_clone/features/auth/screens/setup_profile.dart';
import 'package:whatsapp_clone/features/chat/screens/chat_screen.dart';
import 'package:whatsapp_clone/features/home/screens/contacts_screen.dart';
import 'package:whatsapp_clone/features/home/screens/home_screen.dart';
import 'package:whatsapp_clone/features/landing%20screen/landing_screen.dart';
import 'package:whatsapp_clone/models/user.dart';
import '../features/auth/screens/otp_screen.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case "/":
        return MaterialPageRoute(builder: (context) => LandingScreen());
      case "/otp":
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (context) => OtpScreen(
                number: args['number'],
                country: args['country'],
                verificationId: args['verificationId'],
              ),
        );
      case "/profile":
        return MaterialPageRoute(builder: (context) => SetupProfile());
      case "/home":
        return MaterialPageRoute(builder: (context) => HomeScreen());
      case "/contacts":
        return MaterialPageRoute(builder: (context) => ContactsScreen());
      case "/chat":
        final user = settings.arguments as UserModel;
        return MaterialPageRoute(builder: (context) => ChatScreen(user: user));
      default:
        return MaterialPageRoute(builder: (context) => ErrorPage());
    }
  }
}
