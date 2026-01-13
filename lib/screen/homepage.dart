import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:convert';
import 'dart:io' show Platform, File, Directory;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../model/transaksi.dart';
import '../service/storage_service.dart';
import '../widget/cardstats.dart';
import '../widget/item_transaksi.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomePage> createState() => _StatusHomePage();
}

class _StatusHomePage extends State<HomePage> {
  final LayananPenyimpanan _penyimpanan = LayananPenyimpanan();
  List<Transaksi> _daftarTransaksi = [];
  final _pengontrolNominal = TextEditingController();
  final _pengontrolDeskripsi = TextEditingController();
  double _nilaiSlider = 3;
  bool _modePanik = false;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  void _muatData() async {
    final data = await _penyimpanan.muatTransaksi();
    setState(() {
      _daftarTransaksi = data..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    });
  }

  void _tambahData() {
    final nominal = double.tryParse(_pengontrolNominal.text.replaceAll('.', ''));
    if (nominal == null || nominal <= 0) return;

    final transaksiBaru = Transaksi(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nominal: nominal,
      kepuasan: _nilaiSlider.round(),
      tanggal: DateTime.now(),
      deskripsi: _pengontrolDeskripsi.text.trim(),
    );

    setState(() => _daftarTransaksi.insert(0, transaksiBaru));
    _penyimpanan.simpanTransaksi(_daftarTransaksi);
    _pengontrolNominal.clear();
    _pengontrolDeskripsi.clear();
    setState(() => _nilaiSlider = 3);
    Navigator.pop(context);
  }

  void _hapusData(String id) {
    setState(() => _daftarTransaksi.removeWhere((t) => t.id == id));
    _penyimpanan.simpanTransaksi(_daftarTransaksi);
  }

  void _konfirmasiReset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Hapus Semua Data?",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        content: Text(
          "Semua riwayat transaksi akan dihapus permanen. Yakin?",
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _daftarTransaksi.clear());
              _penyimpanan.hapusSemuaData();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Semua data berhasil dihapus!"),
                  backgroundColor: const Color(0xFF6C63FF),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            child: const Text(
              "HAPUS",
              style: TextStyle(color: Color(0xFFFF5252), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, double> _hitungStatistik() {
    double total = 0, sesal = 0, bahagia = 0;
    for (var t in _daftarTransaksi) {
      total += t.nominal;
      if (t.kepuasan <= 2) sesal += t.nominal;
      if (t.kepuasan >= 4) bahagia += t.nominal;
    }
    return {
      'total': total,
      'nominalSesal': sesal,
      'persenSesal': total == 0 ? 0 : sesal / total,
      'persenBahagia': total == 0 ? 0 : bahagia / total,
    };
  }

  String _generateCSV() {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    
    // Header row (comma-separated CSV format)
    final buffer = StringBuffer();
    buffer.writeln('"Tanggal","Nominal","Kepuasan","Kategori","Deskripsi"');
    
    // Data rows with proper quoting
    for (var t in _daftarTransaksi) {
      String kategori = t.kepuasan <= 2 ? 'Tidak Puas' : (t.kepuasan >= 4 ? 'Puas' : 'Netral');
      String deskripsi = t.deskripsi.replaceAll('"', '""').replaceAll('\n', ' ');
      
      buffer.writeln('"${dateFormat.format(t.tanggal)}","${t.nominal.toInt()}","${t.kepuasan}/5","$kategori","$deskripsi"');
    }
    
    // Summary
    final stats = _hitungStatistik();
    buffer.writeln('');
    buffer.writeln('"RINGKASAN",""');
    buffer.writeln('"Total Pengeluaran","${stats['total']!.toInt()}"');
    buffer.writeln('"Persen Tidak Puas","${(stats['persenSesal']! * 100).toStringAsFixed(1)}%"');
    buffer.writeln('"Persen Puas","${(stats['persenBahagia']! * 100).toStringAsFixed(1)}%"');
    
    return buffer.toString();
  }

  Future<void> _downloadCSVFile() async {
    if (_daftarTransaksi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Belum ada data untuk di-export!"),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final csvData = _generateCSV();
    final dateFormat = DateFormat('yyyy-MM-dd_HH-mm');
    final fileName = 'SpendNote_${dateFormat.format(DateTime.now())}.csv';

    if (kIsWeb) {
      // Web: Download via browser
      final bytes = utf8.encode(csvData);
      final blob = html.Blob([bytes], 'text/csv');
      final url = html.Url.createObjectUrlFromBlob(blob);
      
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      
      html.Url.revokeObjectUrl(url);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("File $fileName berhasil diunduh!"),
          backgroundColor: const Color(0xFF00E676),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      // Android/iOS: Save to temp directory and share
      try {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/$fileName');
        await file.writeAsString(csvData);
        
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Export Data SpendNote',
          text: 'Data pengeluaran dari SpendNote',
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("File siap dibagikan!"),
            backgroundColor: const Color(0xFF00E676),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal export: $e"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _hitungStatistik();
    final bool isToxicFinancial = stats['persenSesal']! > 0.5;
    final formatUang = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final colorText = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: SafeArea(
        child: _modePanik
            ? _buildModePanik(formatUang, stats, colorText)
            : CustomScrollView(
                slivers: [
                  // Custom Header (bukan AppBar standar)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Row: Theme Toggle, Copy, Notification
                          Row(
                            children: [
                              // Theme Toggle Button
                              _buildIconButton(
                                icon: widget.isDarkMode
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                onTap: widget.onThemeChanged,
                                isDark: isDark,
                              ),
                              const Spacer(),
                              // Download CSV File Button
                              _buildIconButton(
                                icon: Icons.download_rounded,
                                onTap: _downloadCSVFile,
                                isDark: isDark,
                              ),
                              const SizedBox(width: 12),
                              // Panic/Alert Button
                              _buildIconButton(
                                icon: _modePanik
                                    ? Icons.visibility_off_rounded
                                    : Icons.notifications_outlined,
                                onTap: () => setState(() => _modePanik = !_modePanik),
                                isDark: isDark,
                                isAlert: !_modePanik,
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Title
                          Text(
                            "Kepuasan Pengeluaran",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: colorText,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Habis berapa ya??",
                            style: TextStyle(
                              fontSize: 14,
                              color: colorText.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stats Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          KartuStatistik(
                            totalPengeluaran: stats['total']!,
                            persenSesal: stats['persenSesal']!,
                            persenBahagia: stats['persenBahagia']!,
                          ),

                          const SizedBox(height: 16),

                          // Warning Banner
                          if (isToxicFinancial)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF2B1212)
                                    : const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? const Color(0xFFFF5252).withOpacity(0.3)
                                      : const Color(0xFFFECACA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    color: Color(0xFFFF5252),
                                    size: 28,
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "🚩 PERHATIAN!!!",
                                          style: TextStyle(
                                            color: Color(0xFFFF5252),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "kayanya berlebihan deh belanja impulsifnya, tenangin diri dulu yaa",
                                          style: TextStyle(
                                            color: isDark
                                                ? const Color(0xFFFFCDD2)
                                                : const Color(0xFF7F1D1D),
                                            fontSize: 13,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Transaction List
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return ItemTransaksi(
                          transaksi: _daftarTransaksi[index],
                          padaHapus: () => _hapusData(_daftarTransaksi[index].id),
                        );
                      },
                      childCount: _daftarTransaksi.length,
                    ),
                  ),

                  // Bottom Padding
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
      ),

      // Floating Action Button
      floatingActionButton: _modePanik
          ? null
          : FloatingActionButton.extended(
              onPressed: _tampilkanModalBawah,
              elevation: 4,
              backgroundColor: const Color(0xFF9B8DFF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              label: const Text(
                "Catat",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    bool isAlert = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isAlert
              ? const Color(0xFFFF5252)
              : (isDark ? Colors.white : Colors.black87),
        ),
      ),
    );
  }

  Widget _buildModePanik(NumberFormat formatUang, Map<String, double> stats, Color colorText) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_clock, size: 80, color: Color(0xFFFF5252)),
            const SizedBox(height: 20),
            Text(
              "STOP BELANJA!",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: colorText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Jika kamu berhenti belanja impulsif sekarang, kamu bisa menghemat total uang sampahmu sebesar:",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 30),
            Text(
              formatUang.format(stats['nominalSesal']),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: Color(0xFF00E676),
              ),
            ),
            const SizedBox(height: 50),
            OutlinedButton(
              onPressed: () => setState(() => _modePanik = false),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorText,
                side: BorderSide(color: colorText.withOpacity(0.2)),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Kembali"),
            ),
          ],
        ),
      ),
    );
  }

  void _tampilkanModalBawah() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, aturStatusModal) {
          final colorText = Theme.of(context).colorScheme.onSurface;
          final isDark = Theme.of(context).brightness == Brightness.dark;

          // Logika Warna Slider
          Color warnaAktif = _nilaiSlider <= 2
              ? const Color(0xFFFF5252)
              : (_nilaiSlider >= 4 ? const Color(0xFF00E676) : Colors.grey);

          String getEmojiKepuasan() {
            if (_nilaiSlider <= 2) return '😫';
            if (_nilaiSlider >= 4) return '🤩';
            return '😐';
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[700] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  "Catat Pengeluaran",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorText,
                  ),
                ),
                const SizedBox(height: 20),

                // Nominal Input
                TextField(
                  controller: _pengontrolNominal,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 28, color: colorText, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: "0",
                    prefixText: "Rp ",
                    prefixStyle: TextStyle(fontSize: 28, color: colorText, fontWeight: FontWeight.bold),
                    hintStyle: TextStyle(color: Colors.grey[600]),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6C63FF), width: 2),
                    ),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 20),

                // Deskripsi Input
                TextField(
                  controller: _pengontrolDeskripsi,
                  style: TextStyle(fontSize: 14, color: colorText),
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Ceritakan pengalamanmu... (opsional)",
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    filled: true,
                    fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 24),

                // Kepuasan Section
                Row(
                  children: [
                    Text(
                      "Seberapa puas?",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colorText,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      getEmojiKepuasan(),
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${_nilaiSlider.toInt()}/5",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: warnaAktif == Colors.grey ? colorText : warnaAktif,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Slider
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 8,
                    activeTrackColor: warnaAktif,
                    inactiveTrackColor: Colors.grey.withOpacity(0.2),
                    thumbColor: warnaAktif,
                    tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 4),
                    activeTickMarkColor: Colors.white.withOpacity(0.5),
                    inactiveTickMarkColor: Colors.grey.withOpacity(0.4),
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                    overlayColor: warnaAktif.withOpacity(0.2),
                  ),
                  child: Slider(
                    value: _nilaiSlider,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (val) => aturStatusModal(() => _nilaiSlider = val),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _tambahData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9B8DFF),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Simpan Catatan",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}