import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class KartuStatistik extends StatefulWidget {
  final double totalPengeluaran;
  final double persenSesal;
  final double persenBahagia;

  const KartuStatistik({
    super.key,
    required this.totalPengeluaran,
    required this.persenSesal,
    required this.persenBahagia,
  });

  @override
  State<KartuStatistik> createState() => _KartuStatistikState();
}

class _KartuStatistikState extends State<KartuStatistik> {
  bool _isLegendExpanded = false;

  @override
  Widget build(BuildContext context) {
    final formatUang = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Warna Teks Dinamis
    final Color warnaUtama = isDark ? Colors.white : const Color(0xFF1D1D1F);
    final Color warnaSub = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    // Persentase sisanya (netral)
    final double persenNetral = (1.0 - widget.persenSesal - widget.persenBahagia).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          if (isDark)
            BoxShadow(
              color: Colors.black.withAlpha(51),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        children: [
          // Label atas
          Text(
            "TOTAL PENGELUARANMU",
            style: TextStyle(
              color: warnaSub,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),

          // Nominal besar
          Text(
            formatUang.format(widget.totalPengeluaran),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: warnaUtama,
              letterSpacing: -1,
            ),
          ),

          const SizedBox(height: 20),

          // Row persentase
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPercentLabel(
                "💸 Ga Puas",
                widget.persenSesal,
                const Color(0xFFFF5252),
                warnaUtama,
              ),
              _buildPercentLabel(
                "✨ Puas",
                widget.persenBahagia,
                const Color(0xFF00E676),
                warnaUtama,
                alignEnd: true,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress Bar dengan 3 warna
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: (widget.persenSesal * 100).toInt().clamp(1, 100),
                    child: Container(color: const Color(0xFFFF5252)),
                  ),
                  Expanded(
                    flex: (persenNetral * 100).toInt().clamp(1, 100),
                    child: Container(color: isDark ? Colors.grey[700] : Colors.grey[300]),
                  ),
                  Expanded(
                    flex: (widget.persenBahagia * 100).toInt().clamp(1, 100),
                    child: Container(color: const Color(0xFF00E676)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Expandable Legend Section
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
            onTap: () {
              setState(() {
                _isLegendExpanded = !_isLegendExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.white.withAlpha(13) 
                    : Colors.grey.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isLegendExpanded ? "Sembunyikan Keterangan" : "Lihat Keterangan",
                    style: TextStyle(
                      color: warnaSub,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _isLegendExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: warnaSub,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),

          // Animated Legend Content
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLegendRow(
                    dotColor: const Color(0xFFFF5252),
                    labelColor: "Merah",
                    description: "Kurang Puas (Menyesalinya)",
                    textColor: warnaSub,
                  ),
                  const SizedBox(height: 6),
                  _buildLegendRow(
                    dotColor: isDark ? Colors.grey[500]! : Colors.grey[400]!,
                    labelColor: "Abu-abu",
                    description: "Netral (Oke saja)",
                    textColor: warnaSub,
                  ),
                  const SizedBox(height: 6),
                  _buildLegendRow(
                    dotColor: const Color(0xFF00E676),
                    labelColor: "Hijau",
                    description: "Puas (Senang sekali!)",
                    textColor: warnaSub,
                  ),
                ],
              ),
            ),
            crossFadeState: _isLegendExpanded 
                ? CrossFadeState.showSecond 
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentLabel(String label, double persen, Color aksen, Color textColor, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: aksen,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "${(persen * 100).toStringAsFixed(0)}%",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );
  }

  /// Legend row: ● Merah: Kurang Puas (Menyesalinya)
  Widget _buildLegendRow({
    required Color dotColor,
    required String labelColor,
    required String description,
    required Color textColor,
  }) {
    return Row(
      children: [
        // Dot/Bullet
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        // "Merah:" atau "Abu-abu:" atau "Hijau:" - warna sesuai dot
        Text(
          "$labelColor: ",
          style: TextStyle(
            color: dotColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        // Deskripsi - warna abu-abu
        Text(
          description,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}