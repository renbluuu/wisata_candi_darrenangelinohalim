import 'package:flutter/material.dart';
// Mengimpor paket encrypt untuk enkripsi & dekripsi AES
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Variabel state profil pengguna
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  @override
  void initState() {
    super.initState();
    // Memuat data profil saat layar pertama kali dibuat
    _loadProfileData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Memuat ulang data profil ketika layar/tab diaktifkan kembali
    _loadProfileData();
  }

  // Mengambil dan mendekripsi fullName serta username dari SharedPreferences
  Future<void> _loadProfileData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool signedIn = prefs.getBool('isSignedIn') ?? false;
    final String encryptedFullName = prefs.getString('fullName') ?? '';
    final String encryptedUserName = prefs.getString('username') ?? '';
    final String keyString = prefs.getString('key') ?? '';
    final String ivString = prefs.getString('iv') ?? '';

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

    // Menghitung jumlah candi favorit yang tersimpan di SharedPreferences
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
    });
  }

  // Mengarahkan ke halaman Sign In lalu memuat ulang data setelah kembali
  Future<void> signIn() async {
    await Navigator.pushNamed(context, '/signin');
    await _loadProfileData();
  }

  // Mengubah isSignedIn menjadi false dan mengosongkan fullName, username, serta password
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

  // Mengenkripsi nama lengkap baru sebelum menyimpannya ke key 'fullName'
  Future<void> editFullName() async {
    final TextEditingController nameController = TextEditingController(
      text: fullName,
    );

    final String? newFullName = await showDialog<String>(
      context: context,
      builder: (context) {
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
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, nameController.text.trim()),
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

    // Gunakan key & iv yang tersimpan, atau buat baru jika belum ada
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
                // Bagian header foto profil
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
                          child: const CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage(
                              'images/placeholder_image.png',
                            ),
                          ),
                        ),
                        if (isSignedIn)
                          IconButton(
                            onPressed: () {},
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Bagian informasi username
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

                // Bagian informasi nama lengkap & tombol edit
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

                // Bagian jumlah favorit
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

                // Bagian tombol Sign In / Sign Out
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
