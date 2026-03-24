import 'package:flutter/material.dart';

class OnboardingPageThree extends StatelessWidget {
  const OnboardingPageThree({super.key});

  @override
  Widget build(BuildContext context) {
    final mqsize = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.only(top: 20,bottom: 20),
      child: Column(
        children: [
          SizedBox(height: 30),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 30,
              ),
              children: [
                TextSpan(
                  text: "Get",
                  style: TextStyle(
                   color:Colors.white,fontSize: 30,fontFamily: 'A',
                  ),
                ),
                WidgetSpan(
                  child: SizedBox(width: 7), // Custom space
                ),
                TextSpan(
                  text: "Clear",
                  style: TextStyle( color: Color(0xff088BDC),
fontFamily: 'A',fontSize: 30,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "Answers",
            style: TextStyle(fontSize: 30,fontFamily: 'A',  color: Color(0xffFF7B00),),
          ),
          SizedBox(height: 3),
          Text(
            "Turn fault codes into\nreal repair insights.",
            style: TextStyle(
              fontSize: 20,fontFamily: 'At',fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          // Image with similar height and aspect ratio
          Container(
            height: mqsize.height * 0.60,
            width: mqsize.width*1,// Adjusted height for the image
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/Group 13.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}