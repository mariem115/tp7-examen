import 'package:flutter/material.dart';

import '../api.dart';
import '../models/absence.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../utils.dart';
import '../widgets/student_selector.dart';

// Questions 2 and 3 of the TP:
// department -> class -> student, then the table of his absences
// with the buttons Ajouter (+), Modifier and Supprimer.
class AbsenceScreen extends StatefulWidget {
  const AbsenceScreen({super.key});

  @override
  State<AbsenceScreen> createState() => _AbsenceScreenState();
}

class _AbsenceScreenState extends State<AbsenceScreen> {
  Etudiant? etudiant;
  List<Absence> absences = [];
  Absence? selected; // absence selected in the table
  bool loading = false;

  // text zones for the name and first name of the student
  final nomController = TextEditingController();
  final prenomController = TextEditingController();

  void onStudentChanged(Etudiant? value) {
    setState(() {
      etudiant = value;
      absences = [];
      selected = null;
      nomController.text = value?.nom ?? "";
      prenomController.text = value?.prenom ?? "";
    });
    if (value != null) loadAbsences();
  }

  // GET /etudiants/{nce}/absences
  Future<void> loadAbsences() async {
    String nce = etudiant!.nce;
    setState(() => loading = true);
    try {
      var data = await apiGetList("/etudiants/$nce/absences");
      if (!mounted || etudiant?.nce != nce) return;
      setState(() {
        absences = data.map((j) => Absence.fromJson(j)).toList();
        selected = null;
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // Subjects of the student's class (GET /classes/{codClass}/classmats).
  // If the class has no subject yet, all the subjects are proposed.
  Future<List<Matiere>> loadMatieres() async {
    var data = await apiGetList("/classes/${etudiant!.classe!.codClass}/classmats");
    List<Matiere> matieres =
        data.map((j) => Matiere.fromJson(j["matiere"])).toList();
    if (matieres.isEmpty) {
      data = await apiGetList("/matieres");
      matieres = data.map((j) => Matiere.fromJson(j)).toList();
    }
    return matieres;
  }

  // POST /absences (add) or PUT /absences/{id} (update)
  Future<bool> saveAbsence(Absence absence) async {
    try {
      if (absence.id == null) {
        await apiPost("/absences", absence.toJson());
      } else {
        await apiPut("/absences/${absence.id}", absence.toJson());
      }
      if (!mounted) return true;
      showMessage(
          context, absence.id == null ? "Absence ajoutée" : "Absence modifiée");
      loadAbsences();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /absences/{id}
  Future<void> deleteAbsence() async {
    Absence absence = selected!;
    bool ok = await confirmDelete(context,
        "Supprimer l'absence du ${formatDate(absence.dateA)} en ${absence.matiere.codMat} ?");
    if (!ok) return;
    try {
      await apiDelete("/absences/${absence.id}");
      if (!mounted) return;
      showMessage(context, "Absence supprimée");
      loadAbsences();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // Form used to add (absence == null) or update an absence
  Future<void> openForm(Absence? absence) async {
    List<Matiere> matieres;
    try {
      matieres = await loadMatieres();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return;
    }
    if (!mounted) return;
    if (matieres.isEmpty) {
      showMessage(context, "Aucune matière : ajoutez d'abord des matières",
          error: true);
      return;
    }
    // the subject of the absence must be in the list of the dropdown
    if (absence != null &&
        !matieres.any((m) => m.codMat == absence.matiere.codMat)) {
      matieres.add(absence.matiere);
    }

    final formKey = GlobalKey<FormState>();
    String? codMat = absence?.matiere.codMat;
    String dateA = absence?.dateA ?? toApiDate(DateTime.now());
    final dateController = TextEditingController(text: formatDate(dateA));
    final nhaController = TextEditingController(
        text: absence == null ? "" : formatNumber(absence.nha));

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(absence == null ? "Ajouter une absence" : "Modifier l'absence"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: codMat,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: "Matière (CodMat)"),
                  items: matieres
                      .map((m) => DropdownMenuItem<String>(
                            value: m.codMat,
                            child: Text("${m.codMat} - ${m.intMat}",
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (value) => codMat = value,
                  validator: (value) =>
                      value == null ? "Choisir une matière" : null,
                ),
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Date (DateA)",
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: DateTime.tryParse(dateA) ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      dateA = toApiDate(picked);
                      dateController.text = formatDate(dateA);
                    }
                  },
                ),
                TextFormField(
                  controller: nhaController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: "Nombre d'heures d'absence (NHA)"),
                  validator: (value) {
                    double? nha = parseNumber(value ?? "");
                    if (nha == null) return "Nombre obligatoire (ex: 1.5)";
                    if (nha <= 0 || nha > 12) return "Entre 0 et 12 heures";
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              var newAbsence = Absence(
                id: absence?.id,
                nce: etudiant!.nce,
                matiere: matieres.firstWhere((m) => m.codMat == codMat),
                dateA: dateA,
                nha: parseNumber(nhaController.text)!,
              );
              bool ok = await saveAbsence(newAbsence);
              if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    super.dispose();
  }

  Widget absencesTable() {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (absences.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: Text("Aucune absence pour cet étudiant")),
      );
    }
    return DataTable(
      showCheckboxColumn: false,
      columns: const [
        DataColumn(label: Text("DateA")),
        DataColumn(label: Text("CodMat")),
        DataColumn(label: Text("NHA"), numeric: true),
      ],
      rows: absences
          .map((a) => DataRow(
                selected: selected?.id == a.id,
                // tap a line to select it (tap again to unselect)
                onSelectChanged: (_) => setState(() {
                  selected = selected?.id == a.id ? null : a;
                }),
                cells: [
                  DataCell(Text(formatDate(a.dateA))),
                  DataCell(Text(a.matiere.codMat)),
                  DataCell(Text(formatNumber(a.nha))),
                ],
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gestion des absences")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StudentSelector(onChanged: onStudentChanged),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: nomController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Nom",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: prenomController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Prénom",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (etudiant != null) ...[
            const Text(
              "Absences (touchez une ligne pour la sélectionner)",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            absencesTable(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: selected == null ? null : () => openForm(selected),
                    icon: const Icon(Icons.edit),
                    label: const Text("Mettre à jour"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: selected == null ? null : deleteAbsence,
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: const Text("Supprimer"),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 70), // space for the + button
        ],
      ),
      // Ajouter: the "+" button at the bottom of the window
      floatingActionButton: etudiant == null
          ? null
          : FloatingActionButton(
              tooltip: "Ajouter une absence",
              onPressed: () => openForm(null),
              child: const Icon(Icons.add),
            ),
    );
  }
}
