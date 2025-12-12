import 'package:flutter/material.dart';
import 'package:list_todo/views/Auth/Login/login_screens.dart';
import 'package:list_todo/views/HomeScreen/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      // ecoute les changementsde l'authentification
      stream: Supabase.instance.client.auth.onAuthStateChange, 
      // construit la page approprié aux changements
      builder: (context, snapshot){
        //chargement
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        //verification si la session est valide
        final session = snapshot.hasData? snapshot.data!.session :null;
        if (session != null) {
          return const HomeScreen();
          
        }else {
          return const LoginScreens();
        }
      });
  }
}