import 'package:flutter/material.dart';
import 'views/login_view.dart';

void main() {
  runApp(const ContactsMsgApp());
}

class ContactsMsgApp extends StatelessWidget {
  const ContactsMsgApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contacts & Messages App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey.shade50,
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginView(),
    );
  }
}
