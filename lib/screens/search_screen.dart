import 'package:flutter/material.dart';
import 'package:widget_wisata_candi/models/candi.dart';
import 'package:widget_wisata_candi/data/candi_data.dart';
import 'package:widget_wisata_candi/screens/detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  //TODO 1: Buat variabel untuk menampung input pencarian candi
  List<Candi> _filteredCandis = candiList;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO 2: Buat appbar dengan judul pencarian candi
      appBar: AppBar(title: Text('Pencarian Candi')),
      // TODO 3: Buat body dengan column
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.deepPurple[50],
                  borderRadius: BorderRadius.circular(5.0),
                ),
                child: Column(
                  children: <Widget>[
                    // TODO 4: Buat textfield untuk input pencarian candi
                    TextField(
                      autofocus: false,
                      //TODO 6: Iplementasi fitur pencarian candi
                      controller: _searchController,
                      onChanged: (String value) {
                        setState(() {
                          _searchQuery = value;
                          _filteredCandis = candiList
                              .where(
                                (Candi candi) => candi.name
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase()),
                              )
                              .toList();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari candi...',
                        prefixIcon: Icon(Icons.search),
                        //TODO 7: Impelmentasi pengosongan input pencarian candi
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _filteredCandis = candiList;
                                    _searchController.clear();
                                  });
                                },
                                icon: Icon(Icons.clear),
                              )
                            : const SizedBox(),
                        border: InputBorder.none,
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.deepPurple),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 12.0,
                        ),
                      ),
                    ),
                    // TODO 5: Buat listview untuk menampilkan hasil pencarian candi
                    Expanded(
                      child: ListView.builder(
                        itemCount: _filteredCandis.length,
                        itemBuilder: (context, index) {
                          final candi = _filteredCandis[index];
                          //TODO 8: Buat card untuk menampilkan hasil pencarian candi
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DetailScreen(candi: candi),
                                ),
                              );
                            },
                            child: Hero(
                              tag: 'candi_${candi.name.replaceAll(" ", "_")}',
                              child: Card(
                                margin: EdgeInsets.symmetric(
                                  horizontal: 16.0,
                                  vertical: 4.0,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 100,
                                      padding: EdgeInsets.all(8.0),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                        child: Image.asset(
                                          candi.imageAsset,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            candi.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 4.0),
                                          Text(candi.location),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
