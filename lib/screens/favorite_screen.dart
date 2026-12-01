import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/models/candi.dart';
import 'package:wisata_candi/screens/detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  // TODO 1 : buat variabel yang dibutuhkan
  List<Candi> _favoriteCandis = [];
  bool _isSignedIn = false;

  // TODO 2 : panggil pemuatan data saat layar dibuat
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // TODO 3 : baca status sign in dan daftar favorit dari SharedPreferences
  void _loadFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;

    final List<Candi> favorites = candiList
        .where((Candi candi) => prefs.getBool('favorite_${candi.name}') ?? false)
        .toList();

    if (!mounted) return;
    setState(() {
      _isSignedIn = signedIn;
      _favoriteCandis = favorites;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO 4 : buat appBar dengan judul Favorit
      appBar: AppBar(title: const Text('Favorit')),
      // TODO 5 : tampilkan isi sesuai kondisi
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!_isSignedIn) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, size: 48, color: Colors.deepPurple),
            const SizedBox(height: 12),
            const Text('Silakan sign in untuk melihat candi favorit'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/signin');
              },
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
    }

    if (_favoriteCandis.isEmpty) {
      return const Center(child: Text('Belum ada candi favorit'));
    }

    return ListView.builder(
      itemCount: _favoriteCandis.length,
      itemBuilder: (context, index) {
        final candi = _favoriteCandis[index];
        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailScreen(candi: candi),
              ),
            );
            _loadFavorites();
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  width: 100,
                  height: 100,
                  child: Hero(
                    tag: candi.imageAsset,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(candi.imageAsset, fit: BoxFit.cover),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          candi.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(candi.location),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}