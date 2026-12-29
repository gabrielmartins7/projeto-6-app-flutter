import 'package:intl/intl.dart';

// Exemplo: 25/12/2026 09:00
String formatarDataHora(DateTime data) =>
    DateFormat('dd/MM/yyyy HH:mm').format(data);
