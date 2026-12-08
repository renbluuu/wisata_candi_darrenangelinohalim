import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
// Mengimpor paket encrypt untuk dekripsi AES
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _isSignedIn = false;
  bool _obscurePassword = true;

  // Mengambil data terenkripsi, key, dan iv dari SharedPreferences lalu mendekripsinya
  Future<Map<String, String>> _retrieveAndDecryptDataFromPrefs(
    SharedPreferences prefs,
  ) async {
    final String encryptedFullName = prefs.getString('fullName') ?? '';
    final String encryptedUsername = prefs.getString('username') ?? '';
    final String encryptedPassword = prefs.getString('password') ?? '';
    final String keyString = prefs.getString('key') ?? '';
    final String ivString = prefs.getString('iv') ?? '';

    // Kembalikan map kosong jika data kredensial atau kunci belum lengkap
    if (encryptedUsername.isEmpty ||
        encryptedPassword.isEmpty ||
        keyString.isEmpty ||
        ivString.isEmpty) {
      return {};
    }

    // Merekonstruksi Key dan IV dari format Base64
    final encrypt.Key key = encrypt.Key.fromBase64(keyString);
    final encrypt.IV iv = encrypt.IV.fromBase64(ivString);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    // Mendekripsi fullName, username, dan password
    final String decryptedFullName = encryptedFullName.isNotEmpty
        ? encrypter.decrypt64(encryptedFullName, iv: iv)
        : '';
    final String decryptedUsername = encrypter.decrypt64(
      encryptedUsername,
      iv: iv,
    );
    final String decryptedPassword = encrypter.decrypt64(
      encryptedPassword,
      iv: iv,
    );

    return {
      'fullName': decryptedFullName,
      'username': decryptedUsername,
      'password': decryptedPassword,
    };
  }

  // Memproses login dengan membandingkan input pengguna dan hasil dekripsi
  void _signIn() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String enteredUsername = _usernameController.text.trim();
      final String enteredPassword = _passwordController.text.trim();

      if (enteredUsername.isEmpty || enteredPassword.isEmpty) {
        setState(() {
          _errorText = 'Nama pengguna dan kata sandi harus diisi.';
        });
        return;
      }

      final Map<String, String> decryptedData =
          await _retrieveAndDecryptDataFromPrefs(prefs);

      if (decryptedData.isEmpty) {
        setState(() {
          _errorText =
              'Pengguna belum terdaftar. Silakan daftar terlebih dahulu.';
        });
        return;
      }

      final String savedUsername = decryptedData['username'] ?? '';
      final String savedPassword = decryptedData['password'] ?? '';

      if (enteredUsername == savedUsername &&
          enteredPassword == savedPassword) {
        setState(() {
          _errorText = '';
          _isSignedIn = true;
        });

        // Simpan status login ke SharedPreferences
        await prefs.setBool('isSignedIn', true);

        // Bersihkan tumpukan navigasi lalu arahkan ke layar utama '/'
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            Navigator.pushReplacementNamed(context, '/');
          }
        });
      } else {
        setState(() {
          _errorText = 'Nama pengguna atau kata sandi salah.';
        });
      }
    } catch (e) {
      setState(() {
        _errorText = 'Terjadi kesalahan saat memproses sign in.';
      });
      debugPrint('Error saat sign in: $e');
    }
  }

  @override
  void dispose() {
    // Membersihkan controller dari memori
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorText.isNotEmpty ? _errorText : null,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: 'Daftar di sini.',
                          style: const TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            fontSize: 16,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(context, '/signup');
                            },
                        ),
                      ],
                    ),
                  ),
                  if (_isSignedIn) const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
