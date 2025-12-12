import 'package:flutter/material.dart';
import 'package:list_todo/views/composants/constant.dart';

class NoAccountText extends StatelessWidget {
  const NoAccountText({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Don't have an account? ",
        style: TextStyle(
          fontSize:16
        ),),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/Sign_up');
           },
          child: Text("Sign up",
          style: TextStyle(
            fontSize: 16,
            color: blue
          ),),
        ),
      ],
    );
  }
}