import 'package:flutter/material.dart';

final intituleStyle = const TextStyle(color: Colors.grey, fontSize: 18);
final valueStyle = const TextStyle(color: Colors.black, fontSize: 18);
final titleStyle = const TextStyle(
  color: Colors.black,
  fontSize: 24,
  fontWeight: FontWeight.bold,
);

final accronyme =const  TextStyle(color: Colors.white, fontSize: 18);
final accronymeDetail = const TextStyle(color: Colors.white, fontSize: 80,fontWeight: FontWeight.bold);

//my fontSize
double myFontSize(BuildContext context, double baseSize) {
  final width = MediaQuery.of(context).size.width;

  if (width < 360) {
    return baseSize * 0.8;
  } else if (width < 480) {
    return baseSize * 0.9;
  } else if (width < 600) {
    return baseSize;
  } else {
    return baseSize * 1.1;
  }
}

//Initiale
String getInitials(String name) {
  var parts = name.split(' ');
  return parts.length > 1 ? '${parts[0][0]}${parts[1][0]}' : parts[0][0];
}


//label