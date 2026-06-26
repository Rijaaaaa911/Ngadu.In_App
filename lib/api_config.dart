class ApiConfig {
  // Karena domain utama berhasil, kita gunakan base URL standar
  static const String baseUrl = 'https://rasyaalrija.pplg1.my.id/api';

  static const String loginEndpoint = '$baseUrl/login';
  static const String registerEndpoint = '$baseUrl/register';
  static const String postLaporanEndpoint = '$baseUrl/pengaduan';
}
