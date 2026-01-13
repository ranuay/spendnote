import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/transaksi.dart';

class ItemTransaksi extends StatelessWidget {
  final Transaksi transaksi;
  final VoidCallback padaHapus;

  const ItemTransaksi({super.key, required this.transaksi, required this.padaHapus});

  Color _ambilWarna(int nilai) => nilai <= 2 ? const Color(0xFFFF5252) : (nilai >= 4 ? const Color(0xFF00E676) : Colors.grey);
  String _ambilEmoji(int nilai) => nilai <= 2 ? '😫' : (nilai >= 4 ? '🤩' : '😐');

  @override
  Widget build(BuildContext context) {
    final formatUang = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final warnaIndikator = _ambilWarna(transaksi.kepuasan);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Emoji, Nominal, Tanggal, Delete
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emoji
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? Colors.black26 : Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _ambilEmoji(transaksi.kepuasan),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),

              // Nominal & Tanggal
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatUang.format(transaksi.nominal),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('dd MMM, HH:mm').format(transaksi.tanggal),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),

              // Delete Button
              IconButton(
                onPressed: padaHapus,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.grey[500],
                  size: 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),

          // Deskripsi (jika ada)
          if (transaksi.deskripsi.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              transaksi.deskripsi,
              style: TextStyle(
                fontSize: 13,
                color: textColor.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Rating Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: warnaIndikator.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Rating: ${transaksi.kepuasan}/5",
              style: TextStyle(
                color: warnaIndikator,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}