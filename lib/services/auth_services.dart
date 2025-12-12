import 'package:supabase_flutter/supabase_flutter.dart';

class AuthServices {
  final supabase = Supabase.instance.client;

  //login fonction
  Future<AuthResponse> login(String email, String password) async {
    print("Login: $email, password: $password");
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response;
  }

  //Sign up fontion
  Future<AuthResponse> signUp(String email, String password) async {
    final response = await supabase.auth.signUp(
      password: password,
      email: email,
    );
    return response;
  }

  // logout fonction
  Future logout() async {
    await supabase.auth.signOut();
  }

  //ajout de l'user email
  String? getCurrentUserEmail() {
    final session = supabase.auth.currentSession;
    final user = session?.user;
    return user?.email;
  }

}
