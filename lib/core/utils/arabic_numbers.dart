/// Simple helper to convert English digits (0-9) into Arabic numerals (٠-٩)
String toArabicDigits(Object value) {
  const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final text = value.toString();
  final buffer = StringBuffer();

  for (int i = 0; i < text.length; i++) {
    final digit = int.tryParse(text[i]);
    if (digit != null) {
      buffer.write(arabicDigits[digit]);
    } else {
      buffer.write(text[i]);
    }
  }

  return buffer.toString();
}
