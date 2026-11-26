import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../models/absence.dart';
import '../models/etudiant.dart';
import '../utils.dart';
import '../widgets/student_selector.dart';

// Question 6 of the TP: curve of the absence hours in each subject.
// - opened from the statistics screen: the totals are given
// - opened from the dashboard: the student is chosen here and the totals
//   are calculated the same way (Absence.totalParMatiere)
class AbsenceChartScreen extends StatefulWidget {
  final Etudiant? etudiant;
  final Map<String, double>? totals;

  const AbsenceChartScreen({super.key, this.etudiant, this.totals});

  @override
  State<AbsenceChartScreen> createState() => _AbsenceChartScreenState();
}

class _AbsenceChartScreenState extends State<AbsenceChartScreen> {
  Etudiant? etudiant;
  Map<String, double> totals = {};
  bool loading = false;

  @override
  void initState() {
    super.initState();
    etudiant = widget.etudiant;
    totals = widget.totals ?? {};
  }

  void onStudentChanged(Etudiant? value) {
    setState(() {
      etudiant = value;
      totals = {};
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
      setState(() => totals = Absence.totalParMatiere(absences));
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  Widget chart() {
    List<String> matieres = totals.keys.toList();
    List<FlSpot> spots = [];
    double maxY = 0;
    for (int i = 0; i < matieres.length; i++) {
      double value = totals[matieres[i]]!;
      spots.add(FlSpot(i.toDouble(), value));
      if (value > maxY) maxY = value;
    }

    return LineChart(
      LineChartData(
        // half a step of margin on the left and on the right
        minX: -0.5,
        maxX: matieres.length - 0.5,
        minY: 0,
        maxY: maxY + 2,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: Colors.indigo,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true, color: Colors.indigo.shade50),
          ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            axisNameWidget: const Text("Heures (NHA)"),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                if (value != value.roundToDouble()) return const SizedBox();
                return Text(formatNumber(value));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            axisNameWidget: const Text("Matières (CodMat)"),
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 30,
              // one label (the CodMat) under each point
              getTitlesWidget: (value, meta) {
                int index = value.round();
                if (value != index.toDouble() ||
                    index < 0 ||
                    index >= matieres.length) {
                  return const SizedBox();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(matieres[index]),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Courbe des absences")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // the student is chosen here only if no totals were given
            if (widget.totals == null)
              StudentSelector(onChanged: onStudentChanged),
            if (etudiant != null) StudentHeader(etudiant: etudiant!),
            const SizedBox(height: 16),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : etudiant == null
                      ? const Center(child: Text("Choisissez un étudiant"))
                      : totals.isEmpty
                          ? const Center(
                              child: Text("Aucune absence pour cet étudiant"))
                          : Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: chart(),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
