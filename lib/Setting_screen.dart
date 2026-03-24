import 'package:auto_ai_diagnistic/profile.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050A1C),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// Top Row (Back Button + Title)
              Row(
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue
                          ,Color(0xffFF7B00),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1.5), // Border thickness
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black, // Inside color (same as before)
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 22,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Text(
                    "Settings",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// Setting Buttons
              GestureDetector(onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (context)=>ProfileScreen()));
              },
                  child: buildSettingButton("Profile")),
              const SizedBox(height: 10),
              buildSettingButton("Disconnect Device"),
              const SizedBox(height: 10),
              buildSettingButton("Clear Saved Reports"),
              const SizedBox(height: 10),
              buildSettingButton("Privacy Policy"),
              const SizedBox(height: 10),
              buildSettingButton("Terms of Use"),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSettingButton(String title) {
    return Container(
      height: 56,
      width: double.infinity,
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage("assets/images/settingsItemsBackground.png"),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(15),

      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0,horizontal: 1),
        child: Container(
          height: 40,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: Color(0xff131313),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Text(title,style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),),
                Spacer(),
                Icon(Icons.arrow_forward_ios_outlined,size:20,color: Color(0xffFF7B00)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}