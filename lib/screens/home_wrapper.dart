import 'package:flutter/material.dart';
import 'home_screen.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int currentIndex = 0;

  final pages = [
    const HomeScreen(),
    const Center(child: Text("Offers", style: TextStyle(fontSize: 20))),
    const Center(child: Text("Settings", style: TextStyle(fontSize: 20))),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: SafeArea(
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (i) => setState(() => currentIndex = i),

            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 10,

            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,

            selectedFontSize: 12,     // prevents overflow
            unselectedFontSize: 12,   // prevents overflow
            iconSize: 24,

            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.local_offer_outlined),
                label: "Offers",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                label: "Settings",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
