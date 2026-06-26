import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:animate_do/animate_do.dart';
import 'api_config.dart';
import 'dart:convert';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isLoading = false;

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  Future<void> _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Konfirmasi password tidak cocok!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.registerEndpoint),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'name': _namaController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
          'password_confirmation': _confirmPasswordController.text,
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Pendaftaran Berhasil! Silahkan Login.")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Pendaftaran Gagal (${response.statusCode})")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan koneksi: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF4A5678),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                FadeInDown(
                  duration: Duration(milliseconds: 800),
                  child: Text(
                    "BUAT AKUN",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                FadeInDown(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 200),
                  child: Text(
                    "Lengkapi data diri Anda",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                SizedBox(height: 40),

                FadeInLeft(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 400),
                  child: buildRoundedInput("Nama Lengkap", Icons.person_outline, _namaController),
                ),
                SizedBox(height: 16),

                FadeInLeft(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 600),
                  child: buildRoundedInput("Email", Icons.email_outlined, _emailController),
                ),
                SizedBox(height: 16),

                FadeInLeft(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 800),
                  child: buildRoundedInput("Password", Icons.lock_outline, _passwordController, isPassword: true),
                ),
                SizedBox(height: 16),

                FadeInLeft(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 1000),
                  child: buildRoundedInput("Konfirmasi Password", Icons.lock_reset, _confirmPasswordController, isPassword: true),
                ),

                SizedBox(height: 30),

                FadeInUp(
                  duration: Duration(milliseconds: 800),
                  delay: Duration(milliseconds: 1200),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orangeAccent,
                        shape: StadiumBorder(),
                      ),
                      onPressed: _isLoading ? null : () {
                        if (_formKey.currentState!.validate()) {
                          _register();
                        }
                      },
                      child: _isLoading 
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            "DAFTAR SEKARANG",
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildRoundedInput(String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? _isObscure : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
          onPressed: () => setState(() => _isObscure = !_isObscure),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (val) => val!.isEmpty ? "$hint wajib diisi" : null,
    );
  }
}
