import 'package:flutter/material.dart';

import '../api.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../models/etudiant.dart';
import '../utils.dart';

// The 3 lists of the TP:
//  1. all the departments
//  2. the classes of the selected department
//  3. the students of the selected class
// onChanged is called with the selected student (or null).
class StudentSelector extends StatefulWidget {
  final void Function(Etudiant? etudiant) onChanged;

  const StudentSelector({super.key, required this.onChanged});

  @override
  State<StudentSelector> createState() => _StudentSelectorState();
}

class _StudentSelectorState extends State<StudentSelector> {
  List<Departement> departements = [];
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];

  int? codDept; // selected department
  int? codClass; // selected class
  String? nce; // selected student

  @override
  void initState() {
    super.initState();
    loadDepartements();
  }

  // GET /departements
  Future<void> loadDepartements() async {
    try {
      var data = await apiGetList("/departements");
      if (!mounted) return;
      setState(() {
        departements = data.map((j) => Departement.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // GET /departements/{codDept}/classes
  Future<void> onDepartementChanged(int? value) async {
    setState(() {
      codDept = value;
      codClass = null;
      nce = null;
      classes = [];
      etudiants = [];
    });
    widget.onChanged(null);
    if (value == null) return;
    try {
      var data = await apiGetList("/departements/$value/classes");
      if (!mounted || codDept != value) return;
      setState(() {
        classes = data.map((j) => Classe.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // GET /classes/{codClass}/etudiants
  Future<void> onClasseChanged(int? value) async {
    setState(() {
      codClass = value;
      nce = null;
      etudiants = [];
    });
    widget.onChanged(null);
    if (value == null) return;
    try {
      var data = await apiGetList("/classes/$value/etudiants");
      if (!mounted || codClass != value) return;
      setState(() {
        etudiants = data.map((j) => Etudiant.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void onEtudiantChanged(String? value) {
    setState(() => nce = value);
    Etudiant? selected;
    for (var e in etudiants) {
      if (e.nce == value) selected = e;
    }
    widget.onChanged(selected);
  }

  Widget line(String label, Widget dropdown) {
    return Row(
      children: [
        SizedBox(width: 105, child: Text(label)),
        Expanded(child: dropdown),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        line(
          "Département :",
          DropdownButton<int>(
            isExpanded: true,
            hint: const Text("Choisir un département"),
            value: codDept,
            items: departements
                .map((d) => DropdownMenuItem<int>(
                      value: d.codDept,
                      child: Text(d.nomDept),
                    ))
                .toList(),
            onChanged: onDepartementChanged,
          ),
        ),
        line(
          "Classe :",
          DropdownButton<int>(
            isExpanded: true,
            hint: const Text("Choisir une classe"),
            value: codClass,
            items: classes
                .map((c) => DropdownMenuItem<int>(
                      value: c.codClass,
                      child: Text(c.nomClass),
                    ))
                .toList(),
            onChanged: onClasseChanged,
          ),
        ),
        line(
          "Étudiant :",
          DropdownButton<String>(
            isExpanded: true,
            hint: const Text("Choisir un étudiant"),
            value: nce,
            items: etudiants
                .map((e) => DropdownMenuItem<String>(
                      value: e.nce,
                      child: Text("${e.nce} - ${e.nom} ${e.prenom}"),
                    ))
                .toList(),
            onChanged: onEtudiantChanged,
          ),
        ),
      ],
    );
  }
}

// Header of the PDF:
//   Classe : DSI33   Département : TI
//   Etudiant : E1   Nom : Ben Foulen1   Prénom : Foulen1
class StudentHeader extends StatelessWidget {
  final Etudiant etudiant;

  const StudentHeader({super.key, required this.etudiant});

  Widget info(String label, String value) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: "$label : ",
            style: const TextStyle(
                color: Colors.deepPurple, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 20,
          runSpacing: 6,
          children: [
            info("Classe", etudiant.classe?.nomClass ?? ""),
            info("Département", etudiant.classe?.departement?.nomDept ?? ""),
            info("Etudiant", etudiant.nce),
            info("Nom", etudiant.nom),
            info("Prénom", etudiant.prenom),
          ],
        ),
      ),
    );
  }
}
