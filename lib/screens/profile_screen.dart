import 'dart:io' show File;
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  String _imageFile = '';
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;
    final String encryptedFullName = prefs.getString('fullName') ?? '';
    final String encryptedUserName = prefs.getString('username') ?? '';
    final String keyString = prefs.getString('key') ?? '';
    final String ivString = prefs.getString('iv') ?? '';
    final String savedImagePath = prefs.getString('profile_image_path') ?? '';

    String decryptedName = '';
    String decryptedUsername = '';

    if (signedIn &&
        keyString.isNotEmpty &&
        ivString.isNotEmpty &&
        encryptedFullName.isNotEmpty &&
        encryptedUserName.isNotEmpty) {
      try {
        final encrypt.Key key = encrypt.Key.fromBase64(keyString);
        final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        decryptedName = encrypter.decrypt64(encryptedFullName, iv: iv);
        decryptedUsername = encrypter.decrypt64(encryptedUserName, iv: iv);
      } catch (e) {
        debugPrint('Gagal mendekripsi data profil: $e');
      }
    }

    Uint8List? loadedBytes;
    if (!kIsWeb && savedImagePath.isNotEmpty) {
      try {
        final file = File(savedImagePath);
        if (file.existsSync()) {
          loadedBytes = await file.readAsBytes();
        }
      } catch (e) {
        debugPrint('Gagal membaca file gambar profil: $e');
      }
    }

    final int favCount = prefs
        .getKeys()
        .where(
          (key) => key.startsWith('favorite_') && (prefs.getBool(key) ?? false),
        )
        .length;

    if (!mounted) return;
    setState(() {
      isSignedIn = signedIn;
      fullName = decryptedName;
      userName = decryptedUsername;
      favoriteCandiCount = favCount;
      _imageFile = savedImagePath;
      _imageBytes = loadedBytes;
    });
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return;

      final Uint8List bytes = await pickedFile.readAsBytes();
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      if (!kIsWeb) {
        await prefs.setString('profile_image_path', pickedFile.path);
      }

      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageFile = pickedFile.path;
      });
    } catch (e) {
      debugPrint('Gagal mengambil gambar: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat foto dari sumber yang dipilih'),
        ),
      );
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext sheetContext) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  ImageProvider _buildAvatarImage() {
    if (_imageBytes != null && _imageBytes!.isNotEmpty) {
      return MemoryImage(_imageBytes!);
    }
    if (!kIsWeb && _imageFile.isNotEmpty) {
      try {
        final file = File(_imageFile);
        if (file.existsSync()) {
          return FileImage(file);
        }
      } catch (_) {
        // Fallback ke placeholder jika path tidak dapat diakses
      }
    }
    return const AssetImage('images/placeholder_image.png');
  }

  Future<void> signIn() async {
    await Navigator.pushNamed(context, '/signin');
    await _loadProfileData();
  }

  Future<void> signOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fullName', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    if (!mounted) return;
    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
    });
  }

  Future<void> editFullName() async {
    final TextEditingController nameController = TextEditingController(
      text: fullName,
    );

    final String? newFullName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Nama Lengkap'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap Baru',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, nameController.text.trim()),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    nameController.dispose();

    if (newFullName == null || newFullName.isEmpty) return;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String keyString = prefs.getString('key') ?? '';
    String ivString = prefs.getString('iv') ?? '';

    encrypt.Key key;
    encrypt.IV iv;

    if (keyString.isNotEmpty && ivString.isNotEmpty) {
      key = encrypt.Key.fromBase64(keyString);
      iv = encrypt.IV.fromBase64(ivString);
    } else {
      key = encrypt.Key.fromLength(32);
      iv = encrypt.IV.fromLength(16);
      await prefs.setString('key', key.base64);
      await prefs.setString('iv', iv.base64);
    }

    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encryptedNewFullName = encrypter.encrypt(newFullName, iv: iv);
    await prefs.setString('fullName', encryptedNewFullName.base64);

    if (!mounted) return;
    setState(() {
      fullName = newFullName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 150),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: _buildAvatarImage(),
                          ),
                        ),
                        if (isSignedIn)
                          IconButton(
                            onPressed: _showPicker,
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: const Row(
                        children: [
                          Icon(Icons.lock, color: Colors.amber),
                          SizedBox(width: 8),
                          Text(
                            'Pengguna',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': ${userName.isNotEmpty ? userName : '-'}',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: const Row(
                        children: [
                          Icon(Icons.person, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Nama',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': ${fullName.isNotEmpty ? fullName : '-'}',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    if (isSignedIn)
                      IconButton(
                        onPressed: editFullName,
                        icon: const Icon(Icons.edit),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: const Row(
                        children: [
                          Icon(Icons.favorite, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Favorite',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $favoriteCandiCount',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                const SizedBox(height: 20),
                isSignedIn
                    ? TextButton(
                        onPressed: signOut,
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: signIn,
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
