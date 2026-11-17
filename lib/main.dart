import 'package:flutter/material.dart';
import 'package:widget_wisata_candi/screens/detail_screen.dart';
import 'package:widget_wisata_candi/data/candi_data.dart';
import 'package:widget_wisata_candi/screens/home_screen.dart';
import 'package:widget_wisata_candi/screens/profile_screen.dart';
import 'package:widget_wisata_candi/screens/search_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wisata Candi',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // home: DetailScreen(candi: candiList[0]),
      // home: ProfileScreen(),
      // home: SearchScreen(),
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}
