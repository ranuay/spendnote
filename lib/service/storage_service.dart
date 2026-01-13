import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/transaksi.dart';

class LayananPenyimpanan {
  static const String _kunciData = 'data_transaksi';

  Future<List<Transaksi>> muatTransaksi() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString(_kunciData);
    if (dataString == null) return [];

    final List<dynamic> terdekode = jsonDecode(dataString);
    return terdekode.map((e) => Transaksi.dariMap(e)).toList();
  }

  Future<void> simpanTransaksi(List<Transaksi> daftarTransaksi) async {
    final prefs = await SharedPreferences.getInstance();
    final String terenkode = jsonEncode(daftarTransaksi.map((e) => e.keMap()).toList());
    await prefs.setString(_kunciData, terenkode);
  }
  Future<void> hapusSemuaData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciData);
  }
}