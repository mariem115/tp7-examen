import 'package:flutter/material.dart';

import '../api.dart';
import '../models/class_mat.dart';
import '../models/etudiant.dart';
import '../models/note.dart';
import '../utils.dart';
import '../widgets/student_selector.dart';

// Question 7 of the TP: average of each module and general average.
//  - TP module (TP1, TP2):        moyenne = (TP1 + TP2) / 2
//  - course module (DS, Examen):  moyenne = DS * 0.4 + Examen * 0.6
//  - moyenne générale = sum(moyenne * coef) / sum(coef)   (Coef of ClassMat)
class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  Etudiant? etudiant;
  List<ClassMat> modules = []; // subjects of the class (with Coef)
  List<Note> notes = []; // notes of the student
  bool loading = false;

  void onStudentChanged(Etudiant? value) {
    setState(() {
      etudiant = value;
      modules = [];
      notes = [];
    });
    if (value != null) loadData();
  }

  // GET /classes/{codClass}/classmats and GET /etudiants/{nce}/notes
  Future<void> loadData() async {
    String nce = etudiant!.nce;
    setState(() => loading = true);
    try {
      var modulesData =
          await apiGetList("/classes/${etudiant!.classe!.codClass}/classmats");
      var notesData = await apiGetList("/etudiants/$nce/notes");
      if (!mounted || etudiant?.nce != nce) return;
      setState(() {
        modules = modulesData.map((j) => ClassMat.fromJson(j)).toList();
        notes = notesData.map((j) => Note.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // note of the student in one subject (null if no note yet)
  Note? noteOf(String codMat) {
    for (var n in notes) {
      if (n.matiere.codMat == codMat) return n;
    }
    return null;
  }

  // weighted general average (only the modules that have an average)
  double? moyenneGenerale() {
    double total = 0;
    double sumCoef = 0;
    for (var m in modules) {
      double? moyenne = noteOf(m.matiere.codMat)?.moyenne;
      if (moyenne != null) {
        total += moyenne * m.coef;
        sumCoef += m.coef;
      }
    }
    if (sumCoef == 0) return null;
    return total / sumCoef;
  }

  String show(double? value) => value == null ? "-" : formatNumber(value);

  Widget table() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        border: TableBorder.all(color: Colors.grey),
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text("Module")),
          DataColumn(label: Text("TP1"), numeric: true),
          DataColumn(label: Text("TP2"), numeric: true),
          DataColumn(label: Text("DS"), numeric: true),
          DataColumn(label: Text("Exam"), numeric: true),
          DataColumn(label: Text("Moyenne"), numeric: true),
        ],
        rows: modules.map((m) {
          Note? note = noteOf(m.matiere.codMat);
          return DataRow(cells: [
            DataCell(Text("${m.matiere.codMat} (coef ${formatNumber(m.coef)})")),
            DataCell(Text(show(note?.tp1))),
            DataCell(Text(show(note?.tp2))),
            DataCell(Text(show(note?.ds))),
            DataCell(Text(show(note?.examen))),
            DataCell(Text(
              show(note?.moyenne),
              style: const TextStyle(fontWeight: FontWeight.bold),
            )),
          ]);
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double? generale = moyenneGenerale();
    return Scaffold(
      appBar: AppBar(title: const Text("Moyennes de l'étudiant")),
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
            else if (modules.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text("Aucune matière pour cette classe "
                      "(voir « Matières par classe »)"),
                ),
              )
            else ...[
              table(),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Moyenne générale : ${show(generale)}",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "TP : (TP1 + TP2) / 2  —  Cours : DS × 0.4 + Examen × 0.6\n"
                "Moyenne générale pondérée par les coefficients (ClassMat).",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
