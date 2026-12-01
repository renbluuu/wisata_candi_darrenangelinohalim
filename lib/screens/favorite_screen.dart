import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Sesuaikan import di bawah ini dengan nama proyek dan lokasi model/data Candi Anda:
import 'package:widget_wisata_candi/data/candi_data.dart';
import 'package:widget_wisata_candi/models/candi.dart';
import 'package:widget_wisata_candi/screens/detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<dynamic> _favoriteCandiList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<dynamic> loadedFavorites = [];

    // Ganti `candiList` dengan daftar data Candi di proyek Anda
    for (final candi in candiList) {
      final bool isFav = prefs.getBool('favorite_${candi.name}') ?? false;
      if (isFav) {
        loadedFavorites.add(candi);
      }
    }

    if (!mounted) return;
    setState(() {
      _favoriteCandiList = loadedFavorites;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteCandiList.isEmpty
          ? const Center(
              child: Text(
                'Belum ada candi favorit.',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _favoriteCandiList.length,
              itemBuilder: (context, index) {
                final candi = _favoriteCandiList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        candi.imageAsset,
                        width: 80,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      candi.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(candi.location),
                    trailing: const Icon(Icons.favorite, color: Colors.red),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(candi: candi),
                        ),
                      );
                      // Muat ulang daftar favorit setelah kembali dari DetailScreen
                      _loadFavorites();
                    },
                  ),
                );
              },
            ),
    );
  }
}
