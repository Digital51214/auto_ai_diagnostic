import 'package:flutter/material.dart';
class Livedatascreen extends StatefulWidget {
  const Livedatascreen({super.key});

  @override
  State<Livedatascreen> createState() => _LivedatascreenState();
}

class _LivedatascreenState extends State<Livedatascreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff01010D),
      body: Center(
        child: Text("Live Data Screen",style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),),
      ),
    );
  }
}
