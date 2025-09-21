import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:real_estate_property_mangement_app/screens/admin_login_page.dart';
import 'package:real_estate_property_mangement_app/screens/admin_register_page.dart';
import 'package:real_estate_property_mangement_app/screens/dashboard_page.dart';
import 'package:real_estate_property_mangement_app/screens/web_console.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FutureBuilder(
        future: Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            // Check if user is already logged in
            if (FirebaseAuth.instance.currentUser != null) {
              return DashboardPage(); // Home page
            } else {
              return AdminLoginPage();
            }
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
