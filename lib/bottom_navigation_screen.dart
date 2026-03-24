import 'package:auto_ai_diagnistic/HomeScreen.dart';
import 'package:auto_ai_diagnistic/LiveDataScreen.dart';
import 'package:auto_ai_diagnistic/ReportsScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  _BottomNavigationScreenState createState() =>
      _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    Homescreen(),
    Reportsscreen(),
    Livedatascreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // ✅ Back button dabne par app se bahar — koi purani screen nahi aayegi
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          SystemNavigator.pop(); // App minimize / exit
        }
      },
      child: Scaffold(
        body: _screens[_selectedIndex],

        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/Group 17.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // 🔥 Gradient Top Border
                Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xff01010D),
                        Color(0xffFF7B00),
                        Color(0xff088BDC),
                        Color(0xff01010D),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),

                // Bottom Navigation
                BottomNavigationBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  currentIndex: _selectedIndex,
                  onTap: _onItemTapped,
                  selectedItemColor: Colors.white,
                  unselectedItemColor: Colors.white60,
                  type: BottomNavigationBarType.fixed,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.signal_cellular_alt),
                      label: 'Reports',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.wifi),
                      label: 'Live Data',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}