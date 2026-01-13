class Transaksi {
  final String id;
  final double nominal;     // sebelumnya: amount
  final int kepuasan;       // sebelumnya: satisfaction (1-5)
  final DateTime tanggal;   // sebelumnya: date
  final String deskripsi;   // deskripsi transaksi

  Transaksi({
    required this.id,
    required this.nominal,
    required this.kepuasan,
    required this.tanggal,
    this.deskripsi = '',
  });

  // Konversi ke Map untuk disimpan
  Map<String, dynamic> keMap() => {
    'id': id,
    'nominal': nominal,
    'kepuasan': kepuasan,
    'tanggal': tanggal.toIso8601String(),
    'deskripsi': deskripsi,
  };

  // Konversi dari Map (saat muat data)
  factory Transaksi.dariMap(Map<String, dynamic> map) {
    return Transaksi(
      id: map['id'],
      nominal: map['nominal'],
      kepuasan: map['kepuasan'],
      tanggal: DateTime.parse(map['tanggal']),
      deskripsi: map['deskripsi'] ?? '',
    );
  }
}