import 'package:flutter/material.dart';
import 'package:list_todo/services/auth_services.dart';
import 'package:list_todo/views/composants/constant.dart';
import 'package:list_todo/views/composants/default-button.dart';

class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
  });

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formkey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  final authServices = AuthServices();
  void signUp () async {
    final email = _emailController.text;
    final password = _passwordController.text;
    final confirmPassword = _confirmpasswordController.text;

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password don't match")));      
    }

    try {
      await authServices.signUp(email, password);
      Navigator.pop(context);
    }

    catch (e){
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("error: $e")));
      }
    }
  }
  

  @override void dispose (){
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formkey,
      child: Column(
      children: [
        emailTextForms(),
        SizedBox(height: 20,),
        passwordTextforms(),
        SizedBox(height: 20,),
        confirmTextforms(),
        SizedBox(height: 20,),
        DefaultButton(
          text: "Sign up", 
          buttonColor: blue, 
          press: (){
            if (_formkey.currentState!.validate()) {
                signUp();
              }
          })
      ],
    ));
  }

  TextFormField passwordTextforms() {
    return TextFormField(
        controller: _passwordController,
        decoration: InputDecoration(
          labelText: "Password",
          hintText: "Enter your password",
          suffixIcon: Icon(Icons.lock_rounded)
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
          return 'please enter your password';
        } 
          if (value.length < 8) {
          return 'The password must be at least 8 characters long.';
        }
          return null;
      },
      );
  }

  TextFormField confirmTextforms() {
    return TextFormField(
        controller: _confirmpasswordController,
        decoration: InputDecoration(
          hintText: "Confirm your password",
          suffixIcon: Icon(Icons.lock_rounded)
        ),
      );
  }

  TextFormField emailTextForms() {
    return TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          labelText: "Email",
          hintText: "Enter your email",
          suffixIcon: Icon(Icons.email_rounded)
        ),
        validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!emailRegex.hasMatch(value)) {
          return 'Email invalide';
        }
        return null;
          },
        
      );
  }
}