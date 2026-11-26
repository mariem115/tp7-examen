import 'package:flutter/material.dart';

// Shows a message at the bottom of the screen (red for errors).
void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red : Colors.green,
    ),
  );
}

// "2025-11-11" (backend) -> "11-11-2025" (display, like in the PDF)
String formatDate(String date) {
  var parts = date.split("-");
  if (parts.length != 3) return date;
  return "${parts[2]}-${parts[1]}-${parts[0]}";
}

// DateTime -> "2025-11-11" (format expected by the backend)
String toApiDate(DateTime date) {
  String month = date.month.toString().padLeft(2, "0");
  String day = date.day.toString().padLeft(2, "0");
  return "${date.year}-$month-$day";
}

// 6.0 -> "6", 7.5 -> "7.5", 13.333 -> "13.33"
String formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  String text = value.toStringAsFixed(2);
  if (text.endsWith("0")) text = text.substring(0, text.length - 1);
  return text;
}

// Used by the forms: reads a number typed by the user ("7,5" or "7.5")
double? parseNumber(String text) {
  return double.tryParse(text.trim().replaceAll(",", "."));
}

// Confirmation dialog used before deleting something.
Future<bool> confirmDelete(BuildContext context, String text) async {
  bool? ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text("Confirmation"),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text("Annuler"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  return ok ?? false;
}
