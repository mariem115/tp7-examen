import 'package:flutter/material.dart';

import '../api.dart';
import '../models/class_mat.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../models/note.dart';
import '../utils.dart';

// Examen - Question 1: moyenne de tous les absences dans un classe
// moyenne = sum(moyenne module * coef) / sum(coef)
class ClassAveragesScreen extends StatefulWidget {
  const ClassAveragesScreen({super.key});

  @override
  State<ClassAveragesScreen> createState() => _ClassAveragesScreenState();
}

class _ClassAveragesScreenState extends State<ClassAveragesScreen> {
  List<Departement> departements = [];
  List<Classe> classes = [];
  Departement? departement;
  Classe? classe;

  List<Etudiant> etudiants = [];
  List<ClassMat> modules = [];
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    loadDepartements();
  }

  Future<void> loadDepartements() async {
    try {
      var data = await apiGetList("/departements");
      setState(() {
        departements = data.map((j) => Departement.fromJson(j)).toList();
      });
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
    }
  }

  Future<void> onDepartementChanged(Departement? value) async {
    setState(() {
      departement = value;
      classe = null;
      classes = [];
      etudiants = [];
    });
    if (value == null) return;
    try {
      var data = await apiGetList("/departements/${value.codDept}/classes");
      setState(() {
        classes = data.map((j) => Classe.fromJson(j)).toList();
      });
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
    }
  }

  // students + subjects (coef) of the class + all the notes
  Future<void> onClasseChanged(Classe? value) async {
    setState(() {
      classe = value;
      etudiants = [];
    });
    if (value == null) return;
    try {
      var etudiantsData = await apiGetList("/classes/${value.codClass}/etudiants");
      var modulesData = await apiGetList("/classes/${value.codClass}/classmats");
      var notesData = await apiGetList("/notes");
      setState(() {
        etudiants = etudiantsData.map((j) => Etudiant.fromJson(j)).toList();
        modules = modulesData.map((j) => ClassMat.fromJson(j)).toList();
        notes = notesData.map((j) => Note.fromJson(j)).toList();
      });
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
    }
  }

  double? moyenne(Etudiant etudiant) {
    double total = 0;
    double sumCoef = 0;
    for (var m in modules) {
      for (var n in notes) {
        if (n.nce == etudiant.nce &&
            n.matiere.codMat == m.matiere.codMat &&
            n.moyenne != null) {
          total += n.moyenne! * m.coef;
          sumCoef += m.coef;
        }
      }
    }
    if (sumCoef == 0) return null;
    return total / sumCoef;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Moyennes de la classe")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButton<Departement>(
            isExpanded: true,
            hint: const Text("Choisir un département"),
            value: departement,
            items: departements
                .map((d) => DropdownMenuItem(value: d, child: Text(d.nomDept)))
                .toList(),
            onChanged: onDepartementChanged,
          ),
          DropdownButton<Classe>(
            isExpanded: true,
            hint: const Text("Choisir une classe"),
            value: classe,
            items: classes
                .map((c) => DropdownMenuItem(value: c, child: Text(c.nomClass)))
                .toList(),
            onChanged: onClasseChanged,
          ),
          if (classe != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text("Classe : ${classe!.nomClass}"),
                const SizedBox(width: 20),
                Text("Département : ${departement!.nomDept}"),
                const Spacer(),
                Text("Date : ${formatDate(toApiDate(DateTime.now()))}"),
              ],
            ),
            const SizedBox(height: 12),
            DataTable(
              border: TableBorder.all(color: Colors.grey),
              columns: const [
                DataColumn(label: Text("Nom")),
                DataColumn(label: Text("Prenom")),
                DataColumn(label: Text("Moyenne")),
              ],
              rows: etudiants.map((e) {
                double? m = moyenne(e);
                return DataRow(cells: [
                  DataCell(Text(e.nom)),
                  DataCell(Text(e.prenom)),
                  DataCell(Text(m == null ? "-" : formatNumber(m))),
                ]);
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
