import 'package:flutter/material.dart';

import '../api.dart';
import '../models/absence.dart';
import '../utils.dart';

// Examen - Question 2: the 3 modules with the biggest total of
// absence hours (NHA), all classes together.
class TopAbsencesScreen extends StatefulWidget {
  const TopAbsencesScreen({super.key});

  @override
  State<TopAbsencesScreen> createState() => _TopAbsencesScreenState();
}

class _TopAbsencesScreenState extends State<TopAbsencesScreen> {
  List<MapEntry<String, double>> top = []; // CodMat -> total NHA
  Map<String, String> intitules = {}; // CodMat -> IntMat

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // GET /absences, total per subject, sort, keep the first 3
  Future<void> loadData() async {
    try {
      var data = await apiGetList("/absences");
      List<Absence> absences = data.map((j) => Absence.fromJson(j)).toList();
      for (var a in absences) {
        intitules[a.matiere.codMat] = a.matiere.intMat;
      }
      var totals = Absence.totalParMatiere(absences).entries.toList();
      totals.sort((a, b) => b.value.compareTo(a.value));
      setState(() => top = totals.take(3).toList());
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Top 3 des modules (absences)")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DataTable(
            border: TableBorder.all(color: Colors.grey),
            columns: const [
              DataColumn(label: Text("CodMat")),
              DataColumn(label: Text("Intitulé")),
              DataColumn(label: Text("Total NHA")),
            ],
            rows: top
                .map((t) => DataRow(cells: [
                      DataCell(Text(t.key)),
                      DataCell(Text(intitules[t.key] ?? "")),
                      DataCell(Text(formatNumber(t.value))),
                    ]))
                .toList(),
          ),
        ],
      ),
    );
  }
}
