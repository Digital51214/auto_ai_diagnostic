import 'package:flutter/material.dart';

class OnboardingPageOne extends StatelessWidget {
  const OnboardingPageOne({super.key});

  @override
  Widget build(BuildContext context) {
    final mqsize = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.only(top: 30,bottom: 20),
      child: Column(
        children: [
          SizedBox(height: 30),


                Align(alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left:5),
                    child: Column(mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("  Instant Ai",
                          style: TextStyle(fontFamily: 'A',fontSize: 31,
                            color: Colors.white,
                          ),
                        ),

                              Text(
                                "  Diagnostics",
                                style: TextStyle(fontSize: 30, fontFamily: 'A',color: Color(0xffFF7B00)),
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Plug in your OBD2 Adapter, scan\n any vehicle, and get AI-powered\n  fault ode explanations in seconds",
                                style: TextStyle(
                                  fontSize: 18,fontFamily: 'At',fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),]),
                  ),
                ),

          // Image with similar height and aspect ratio
          Container(
            height: mqsize.height * 0.60,
            width: mqsize.width*1,// Adjusted height for the image
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/Group 11.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}