import 'package:flutter/material.dart';
import 'package:widget_wisata_candi/data/candi_data.dart';
import 'package:widget_wisata_candi/models/candi.dart';
import 'package:widget_wisata_candi/widgets/item_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //TODO 1: Buat appbar dengan judul "Widget Wisata Candi"\
      appBar: AppBar(title: const Text('Wisata Candi')),

      //TODO 2: Buat body dengan GridView.builder untuk menampilkan daftar candi
      body: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
        ),
        padding: const EdgeInsets.all(8.0),
        itemCount: candiList.length,
        itemBuilder: (context, index) {
          //TODO 3: Buat ItemCard seabagi return value dari GridView.builder
          Candi candi = candiList[index];
          return ItemCard(candi: candi);
        },
      ),
    );
  }
}
