import 'package:flutter/material.dart';
import 'ex2.dart';
import 'ex4.dart';
import 'package:lab2_2/ex5/ex5.dart';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});@override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exercise02-Lab09',
      home: Exercise05(),
      debugShowCheckedModeBanner: false,
    );
  }
}