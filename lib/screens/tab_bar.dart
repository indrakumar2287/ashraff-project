

import 'package:flutter/material.dart';

class CustomTabBarScreen extends StatefulWidget {
  const CustomTabBarScreen({super.key});

  @override
  State<CustomTabBarScreen> createState() => _CustomTabBarScreenState();
}

class _CustomTabBarScreenState extends State<CustomTabBarScreen>  with SingleTickerProviderStateMixin {

  late TabController _tabController ; 

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex:  1 ) ;
    _tabController.addListener((){
      print("Index Changed >> ${_tabController.index}") ;
    }); 
  }

  @override
  void dispose() {
    _tabController.dispose() ; 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Tab Bar"),
        actions: [
          GestureDetector(
            onTap: (){
              _tabController.animateTo(0) ;
            },
            child: Icon(Icons.home),
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.home),
              text: "Home",
            ),
            // SizedBox(
            //   width: 300,
            //   child: Icon(Icons.home),
            // ),
             Tab(
              icon: Icon(Icons.search),
              text: "Search",
            ),
             Tab(
              icon: Icon(Icons.person),
              text: "Profile",
            ),
             Tab(
              icon: Icon(Icons.image),
              text: "Gallary",
            ),
          ], 
          dividerColor: Colors.black,
          indicatorColor: Colors.red,
          // isScrollable: true,
          // tabAlignment: TabAlignment.start,
          labelColor: Colors.red,
    
          
        )
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
        CustomScreen(title: "Home",),
        CustomScreen(title: "Search",),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person), 
              Text("Profile Screen"), 
              GestureDetector(
                onTap: (){
                  _tabController.animateTo(0) ;

                      print("Previos Index > ${_tabController.previousIndex}") ; 
     
                },
                
                child: Chip(label: Text("Tab 0"),))
            ],
          ),
        ),
             CustomScreen(title: "Gallary",),
        
      ]),
      
    );
  }
}

class CustomScreen extends StatelessWidget {
  const CustomScreen({super.key, required this.title});

  final String title ; 

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(title),
    );
  }
}


