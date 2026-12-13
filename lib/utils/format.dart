/// Format angka gaya Indonesia: titik untuk ribuan, koma untuk desimal.
/// Contoh: 285781 -> "285.781", 5715.6 -> "5.715,6".
String formatAngka(double v) {
  final negatif = v < 0;
  final dibulat = (v.abs() * 10).round() / 10;
  final bulat = dibulat.floor();
  final desimal = ((dibulat - bulat) * 10).round();
  final ribuan = bulat
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
  final hasil = desimal == 0 ? ribuan : '$ribuan,$desimal';
  return negatif ? '-$hasil' : hasil;
}
