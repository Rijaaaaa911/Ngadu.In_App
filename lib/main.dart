import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'package:animate_do/animate_do.dart';
import 'login_page.dart';
import 'api_config.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ZoomIn(
          duration: Duration(milliseconds: 800),
          child: Image.asset(
            'Assets/LogoNgadu.in.png',
            width: screenWidth * 0.95,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class OrderPage extends StatefulWidget {
  @override
  _OrderPageState createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  TextEditingController judulController = TextEditingController();
  TextEditingController isiController = TextEditingController();
  TextEditingController lokasiController = TextEditingController();
  TextEditingController nikController = TextEditingController();
  TextEditingController namaController = TextEditingController();
  TextEditingController noHpController = TextEditingController();

  String? selectedKategori;
  File? _image;
  final picker = ImagePicker();

  Future getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
    });
  }

  Future<void> _submitLaporan() async {
    setState(() => _isLoading = true);
    try {
      var request = http.MultipartRequest('POST', Uri.parse(ApiConfig.postLaporanEndpoint));
      request.fields['judul'] = judulController.text;
      request.fields['isi'] = isiController.text;
      request.fields['lokasi'] = lokasiController.text;
      request.fields['kategori'] = selectedKategori ?? '';
      request.fields['nik'] = nikController.text;
      request.fields['nama'] = namaController.text;
      request.fields['no_hp'] = noHpController.text;

      if (_image != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'gambar',
          _image!.path,
          contentType: MediaType('image', 'jpg'),
        ));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Tampilkan Dialog Sukses & Logout Otomatis
        showDialog(
          context: context,
          barrierDismissible: false, // User harus klik OK
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Text("Berhasil!"),
              ],
            ),
            content: Text("Laporan Anda telah terkirim. Untuk mencegah spam, silakan login kembali untuk mengirim laporan baru."),
            actions: [
              TextButton(
                onPressed: () {
                  // Kembali ke halaman Login dan hapus semua history navigasi
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                    (route) => false,
                  );
                },
                child: Text("OK, LOGOUT", style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? "Gagal mengirim laporan")),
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

  void _showPicker(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(leading: Icon(Icons.photo_library), title: Text('Galeri'), onTap: () { getImage(ImageSource.gallery); Navigator.pop(context); }),
                ListTile(leading: Icon(Icons.photo_camera), title: Text('Kamera'), onTap: () { getImage(ImageSource.camera); Navigator.pop(context); }),
              ],
            ),
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF4A5678),
      appBar: AppBar(
        title: FadeInDown(child: Text("FORM PENGADUAN")), 
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
                (route) => false,
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              FadeInDown(
                duration: Duration(milliseconds: 800),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 20),
                  child: Image.asset('Assets/LogoNgadu.in.png', fit: BoxFit.contain),
                ),
              ),
              buildInput("NIK", "Masukkan 16 digit NIK", nikController, keyboardType: TextInputType.number),
              buildInput("Nama Pelapor", "Nama lengkap Anda", namaController),
              buildInput("No. HP", "Contoh: 0812...", noHpController, keyboardType: TextInputType.phone),
              buildInput("Judul Laporan", "Contoh: Jalan Rusak", judulController),
              buildInput("Isi Laporan", "Detail pengaduan...", isiController, maxLines: 3),
              buildInput("Lokasi", "Alamat lengkap kejadian", lokasiController),
              buildDropdown("Kategori", ["Infrastruktur", "Keamanan", "Kesehatan", "Lainnya"], (val) {
                setState(() => selectedKategori = val);
              }),
              SizedBox(height: 10),
              FadeInUp(
                delay: Duration(milliseconds: 800),
                child: GestureDetector(
                  onTap: () => _showPicker(context),
                  child: Container(
                    height: 150, width: double.infinity,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey)),
                    child: _image == null
                        ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, size: 50, color: Colors.grey), Text("Klik untuk Unggah Foto", style: TextStyle(color: Colors.grey))])
                        : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(_image!, fit: BoxFit.cover)),
                  ),
                ),
              ),
              SizedBox(height: 30),
              FadeInUp(
                delay: Duration(milliseconds: 900),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: EdgeInsets.all(15), backgroundColor: Colors.orangeAccent, shape: StadiumBorder()),
                    onPressed: _isLoading ? null : () {
                      if (_formKey.currentState!.validate()) { _submitLaporan(); }
                    },
                    child: _isLoading ? CircularProgressIndicator(color: Colors.white) : Text("KIRIM PENGADUAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildInput(String label, String hint, TextEditingController ctrl, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: FadeInLeft(
        child: TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label, 
            hintText: hint, 
            filled: true, 
            fillColor: Colors.white, 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
          ),
          validator: (val) => val!.isEmpty ? "$label wajib diisi" : null,
        ),
      ),
    );
  }

  Widget buildDropdown(String label, List<String> items, Function(String?) onChanged) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: FadeInLeft(
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: label, 
            filled: true, 
            fillColor: Colors.white, 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)
          ),
          items: items.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
          onChanged: onChanged,
          validator: (val) => val == null ? "Pilih $label" : null,
        ),
      ),
    );
  }
}
