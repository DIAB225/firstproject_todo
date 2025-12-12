import 'package:flutter/material.dart';

class DefaultButton extends StatelessWidget {
  const DefaultButton({
    super.key, required this.text, required this.buttonColor, required this.press,
  });
  final String text;
  final Color buttonColor;
  final VoidCallback press;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: TextButton(
       style: TextButton.styleFrom(
        backgroundColor: buttonColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)
        )
        ),
       onPressed: (){
        print("login button pressed");
        press();
       },
       child: Text(text,
       style: TextStyle(
        color: Colors.white,
        fontSize: 18
       ),)),
    );
  }
}

