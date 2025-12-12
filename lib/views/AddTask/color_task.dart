import 'package:flutter/material.dart';

class ColorTask extends StatelessWidget {
  const ColorTask({
    super.key, 
    required this.taskcolor,
    required this.isSelected,
    required this.onTap,
  });
  
  final Color taskcolor;
  final bool isSelected;
  final VoidCallback onTap;
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 8),  
        height: 40,  
        width: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: taskcolor,
        ),
        child: isSelected
            ? Icon(
                Icons.check,  
                color: Colors.white,
                size: 20,  
              )
            : null,
      ),
    );
  }
}