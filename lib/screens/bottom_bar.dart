import 'package:flutter/material.dart';
import 'package:shopping_app/screens/tab_bar.dart';

class CustomBottombarScreen extends StatefulWidget {
  const CustomBottombarScreen({super.key});

  @override
  State<CustomBottombarScreen> createState() => _CustomBottombarScreenState();
}

class _CustomBottombarScreenState extends State<CustomBottombarScreen> {
  final screens = [
    CustomScreen(title: "Home"),
    CustomScreen(title: "Search"),
    SizedBox(),
  ];

  int selectedIndex = 0;

  void updatedSelectedIndex(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: selectedIndex == 2
          ? Center(
              child: GestureDetector(
                onTap: () {
                  updatedSelectedIndex(1);
                },

                child: Text("Navigate to Search"),
              ),
            )
          : screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.orange.withAlpha(200),
        elevation: 18,
        showSelectedLabels: true,
        showUnselectedLabels: false,
        onTap: (val) {
          setState(() {
            selectedIndex = val;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
