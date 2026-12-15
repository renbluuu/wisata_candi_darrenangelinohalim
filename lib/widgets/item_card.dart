import 'package:flutter/material.dart';
import 'package:widget_wisata_candi/models/candi.dart';
import 'package:widget_wisata_candi/screens/detail_screen.dart';

class ItemCard extends StatelessWidget {
  // TODO 1: DEKLARASIKAN VARIABEL YG DIBUTUHKAN DAN PASANG PADA KONSTRUKTOR
  final Candi candi;

  const ItemCard({super.key, required this.candi});

  @override
  Widget build(BuildContext context) {
    //TODO 6: ROUTING KE DETAILSCREEN

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailScreen(candi: candi)),
        );
      },

      child: Card(
        // TODO 2: TETAPKAN PARAPEMETER SHAPE, MARGIN, DAN ELEVATION DARI CARI

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),

        margin: const EdgeInsets.all(8.0),

        elevation: 1.0,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // TODO 3: BUAT IMAGE SEBAGAI ANAK DARI COLUMN

          children: [
            Expanded(
              // TODO: 7. Implementasi Hero animation
              child: Hero(
                tag: candi.imageAsset,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.0),
                  child: Image.asset(
                    candi.imageAsset,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // TODO 4: BUAT TEXT SEBAGAI ANAK DARI COLUMN
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 8),

              child: Text(
                candi.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // TODO 5: BUAT TEXT SEBAGAI ANAK DARI COLUMN
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),

              child: Text(candi.type, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
