// PSYCHOLOGY INSIGHT
if (isToxicFinancial)
Container(
padding: const EdgeInsets.all(16),
// Logika warna langsung menggunakan Theme.of(context)
decoration: BoxDecoration(
color: Theme.of(context).brightness == Brightness.dark
? const Color(0xFF2B1212)
    : const Color(0xFFFEF2F2), // Pink lembut di Light Mode
borderRadius: BorderRadius.circular(16),
border: Border.all(
color: Theme.of(context).brightness == Brightness.dark
? const Color(0xFFFF5252).withOpacity(0.3)
    : const Color(0xFFFECACA)
)
),
child: Row(
children: [
const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF5252), size: 28),
const SizedBox(width: 15),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
"PERHATIAN!!!",
style: TextStyle(
color: Color(0xFFFF5252),
fontWeight: FontWeight.bold,
fontSize: 11,
letterSpacing: 1.0
)
),
const SizedBox(height: 4),
Text(
"Jujur Berlebihan. Mending berhenti sekarang sebelum menyesal di akhir bulan.",
style: TextStyle(
// Warna teks menyesuaikan tema
color: Theme.of(context).brightness == Brightness.dark
? const Color(0xFFFFCDD2) // Merah muda pucat
    : const Color(0xFF7F1D1D), // Merah marun gelap
fontSize: 13,
height: 1.3
),
),
],
),
)
],
),
),