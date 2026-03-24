import 'package:flutter/material.dart';

class OnboardingPageTwo extends StatelessWidget {
  const OnboardingPageTwo({super.key});

  @override
  Widget build(BuildContext context) {
    final mqsize = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Share Reports",
                  style: TextStyle(
                    fontFamily: 'A',
                    fontSize: 31,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "Your Way",
                  style: TextStyle(
                    fontSize: 30,
                    fontFamily: 'A',
                    color: Color(0xffFF7B00),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  "Print, email or text diagnostic\nreports directly to your service\nwriter or customer - right from\nthe app",
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'At',
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.left,
                ),
              ],
            ),
          ),
SizedBox(
  height: mqsize.height*0.02,
),
          Container(
            height: mqsize.height * 0.50,
            width: mqsize.width * 1,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/Group 12.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}