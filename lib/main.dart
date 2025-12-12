import 'package:flutter/material.dart';
import 'package:list_todo/services/auth_gate.dart';
import 'package:list_todo/services/notification_service.dart';
import 'package:list_todo/views/AddTask/task_add_screen.dart';
import 'package:list_todo/views/Auth/Login/login_screens.dart';
import 'package:list_todo/views/Auth/Sign_up/sign_up_screen.dart';
import 'package:list_todo/views/HomeScreen/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
  anonKey:'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVod2Z6cWp3eWhud3NxZnRwcmd5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxMzExMTQsImV4cCI6MjA3ODcwNzExNH0.C-hwbieljeByajdtgTJ4cwgtBMoxjE09kQwLCZinHkE' ,
  url:'https://ehwfzqjwyhnwsqftprgy.supabase.co' );
  await NotificationService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
       
      appBarTheme: AppBarTheme(
        centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
      titleTextStyle: TextStyle(
        color: Color(0xFF8B8B8B),
        fontSize: 18
      ),
     ),

     inputDecorationTheme: InputDecorationThemeData(
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
         borderSide: BorderSide(
          color: Colors.black
        ),
         gapPadding: 10,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: Colors.black
        ),
         gapPadding: 10,
      ),
       errorBorder: OutlineInputBorder(
           borderRadius: BorderRadius.circular(28),
           borderSide: BorderSide(color: Colors.red),
           gapPadding: 10,
       ),  
      focusedErrorBorder: OutlineInputBorder(
           borderRadius: BorderRadius.circular(28),
           borderSide: BorderSide(color: Colors.red),
           gapPadding: 10,
      ),   
      )),
      initialRoute: '/AuthGate',
      routes: {
        '/AuthGate': (context) => AuthGate(),
        '/Login':(context) => LoginScreens(),
        '/Sign_up':(context) => SignUpScreen(),
        '/Home':(context) => HomeScreen(),
        '/Addtask':(context) => TaskAddScreen(),
      },
      home: AuthGate(),
    );
  }
}
