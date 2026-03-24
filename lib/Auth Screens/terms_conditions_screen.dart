import 'package:flutter/material.dart';

class TermsConditions extends StatefulWidget {
  const TermsConditions({super.key});

  @override
  State<TermsConditions> createState() => _TermsConditionsState();
}

class _TermsConditionsState extends State<TermsConditions> {
  late final size = MediaQuery.of(context).size;
  late final w = size.width;
  late final h = size.height;
  late final safeBottom = MediaQuery.of(context).padding.bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF01010D),
      body: Padding(
        padding: EdgeInsets.only(
          left: w * 0.03,
          right: w * 0.03,
          top: h * 0.07,
        ),
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(onTap: (){
                  Navigator.pop(context);
                },
                  child: Image(
                    image: AssetImage('assets/images/privacy.png'),
                    height: h * 0.065,
                  ),
                ),
                SizedBox(width: w*0.09),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Terms ',
                        style: TextStyle(
                          color: Color(0xFF088BDC),
                          fontSize: 25,fontFamily: 'A',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: '& ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,fontFamily: 'A',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: 'Conditions',
                        style: TextStyle(
                          color: Color(0xFFFF7B00),
                          fontSize: 25,fontFamily: 'A',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )


              ],
            ),
            SizedBox(height: h * 0.01),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur in mattis ante. Nam ac diam quis dolor lobortis euismod et eget nunc. Curabitur ullamcorper, nibh vel ultricies commodo, libero tortor viverra velit, sed elementum nunc purus sed ante. Donec sit amet bibendum tellus. Integer vehicula est quis mauris euismod, malesuada c  Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur in mattis ante. Nam ac diam quis dolor lobortis euismod et eget nunc. Curabitur ullamcorper, nibh vel ultricies commodo, libero tortor viverra velit, sed elementum nunc purus sed ante. Donec sit amet bibendum tellus. Integer vehicula est quis mauris euismod, malesuada c Lorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur in mattis ante. Nam ac diam quis dolor lobortis euismod et eget nunc. Curabitur ullamcorper, nibh vel ultricies commodo, libero tortor viverra velit, sed elementum nunc purus sed ante. Donec sit amet bibendum tellus. Integer vehicula est quis mauris euismod, malesuada cLorem ipsum dolor sit amet, consectetur adipiscing elit. Curabitur in mattis ante. Nam ac diam quis dolor lobortis euismod et eget nunc. Curabitur ullamcorper, nibh vel ultricies commodo, libero tortor viverra velit, sed elementum nunc purus sed ante. Donec sit amet bibendum tellus. Integer vehicula est quis mauris euismod, malesuada c    ',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'A',
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}