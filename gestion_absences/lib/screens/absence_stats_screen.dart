import 'package:flutter/material.dart';

import '../api.dart';
import '../models/absence.dart';
import '../models/etudiant.dart';
import '../utils.dart';
import '../widgets/student_selector.dart';
import 'absence_chart_screen.dart';

// Questions 4 and 5 of the TP:
// total of the absence hours (NHA) of a student in each subject,
// and the total for the semester when the "Calculer" button is pressed.
class AbsenceStatsScreen extends StatefulWidget {
  const AbsenceStatsScreen({super.key});

  @override
  State<AbsenceStatsScreen> createState() => _AbsenceStatsScreenState();
}

class _AbsenceStatsScreenState extends State<AbsenceStatsScreen> {
  Etudiant? etudiant;
  Map<String, double> totals = {}; // CodMat -> total NHA
  double? totalSemestre; // shown after "Calculer"
  bool loading = false;

  void onStudentChanged(Etudiant? value) {
    setState(() {
      etudiant = value;
      totals = {};
      totalSemestre = null;
    });
    if (value != null) loadTotals();
  }

  // GET /etudiants/{nce}/absences, then total per subject
  Future<void> loadTotals() async {
    String nce = etudiant!.nce;
    setState(() => loading = true);
    try {
      var data = await apiGetList("/etudiants/$nce/absences");
      if (!mounted || etudiant?.nce != nce) return;
      List<Absence> absences = data.map((j) => Absence.fromJson(j)).toList();
      setState(() {
        totals = Absence.totalParMatiere(absences);
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // "Calculer" button: total of the absences for the semester
  void calculer() {
    double sum = 0;
    for (var value in totals.values) {
      sum += value;
    }
    setState(() => totalSemestre = sum);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Statistiques des absences")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StudentSelector(onChanged: onStudentChanged),
          const SizedBox(height: 12),
          if (etudiant != null) ...[
            StudentHeader(etudiant: etudiant!),
            const SizedBox(height: 8),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (totals.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text("Aucune absence pour cet étudiant")),
              )
            else ...[
              Center(
                child: DataTable(
                  border: TableBorder.all(color: Colors.grey),
                  columns: const [
                    DataColumn(label: Text("CodMat")),
                    DataColumn(label: Text("Total NHA"), numeric: true),
                  ],
                  rows: totals.entries
                      .map((entry) => DataRow(cells: [
                            DataCell(Text(entry.key)),
                            DataCell(Text(formatNumber(entry.value))),
                          ]))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: calculer,
                icon: const Icon(Icons.calculate),
                label: const Text("Calculer"),
              ),
              if (totalSemestre != null) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    "Total des absences / semestre : ${formatNumber(totalSemestre!)}",
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AbsenceChartScreen(
                        etudiant: etudiant,
                        totals: totals,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.show_chart),
                  label: const Text("Afficher la courbe"),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
