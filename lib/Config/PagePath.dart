import 'package:get/get.dart';
import 'package:sampark/Pages/Auth/AuthPage.dart';
import 'package:sampark/Pages/Home/HomePage.dart';
import 'package:sampark/Pages/Update/UpdatePage.dart'; 
import '../Pages/ContactPage/ContactPage.dart';
import '../Pages/ProfilePage/ProfilePage.dart'; // 🔥 YE IMPORT MISSING THA
import '../Pages/Welcome/WelcomePage.dart';

var pagePath = [
  // 🔐 Auth Page
  GetPage(
    name: "/authPage",
    page: () => const AuthPage(),
    transition: Transition.rightToLeft,
  ),

  // 🏠 Home Page
  GetPage(
    name: "/homePage",
    page: () => const HomePage(),
    transition: Transition.rightToLeft,
  ),

  // 👤 Profile Page
  GetPage(
    name: "/profilePage",
    page: () => const ProfilePage(),
    transition: Transition.rightToLeft,
  ),

  // 📞 Contact Page
  GetPage(
    name: "/contactPage",
    page: () => const ContactPage(),
    transition: Transition.rightToLeft,
  ),

  // 🚀 Force Update Page 
  GetPage(
    name: "/updatePage",
    page: () => const UpdatePage(),
    transition: Transition.circularReveal, 
  ),

  // 👋 Welcome Page
  GetPage(
    name: "/welcomePage",
    page: () => const WelcomePage(), 
    transition: Transition.rightToLeft,
  ),
];