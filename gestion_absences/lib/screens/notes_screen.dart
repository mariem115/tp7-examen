import 'package:flutter/material.dart';

import '../api.dart';
import '../models/etudiant.dart';
import '../models/matiere.dart';
import '../models/note.dart';
import '../utils.dart';
import '../widgets/student_selector.dart';

// CRUD of the notes of a student: /notes
// A TP module has TP1 and TP2, a course module has DS and Examen.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  Etudiant? etudiant;
  List<Note> notes = [];
  bool loading = false;

  void onStudentChanged(Etudiant? value) {
    setState(() {
      etudiant = value;
      notes = [];
    });
    if (value != null) loadNotes();
  }

  // GET /etudiants/{nce}/notes
  Future<void> loadNotes() async {
    String nce = etudiant!.nce;
    setState(() => loading = true);
    try {
      var data = await apiGetList("/etudiants/$nce/notes");
      if (!mounted || etudiant?.nce != nce) return;
      setState(() {
        notes = data.map((j) => Note.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // Subjects of the student's class, or all the subjects if the class has none
  Future<List<Matiere>> loadMatieres() async {
    var data =
        await apiGetList("/classes/${etudiant!.classe!.codClass}/classmats");
    List<Matiere> matieres =
        data.map((j) => Matiere.fromJson(j["matiere"])).toList();
    if (matieres.isEmpty) {
      data = await apiGetList("/matieres");
      matieres = data.map((j) => Matiere.fromJson(j)).toList();
    }
    return matieres;
  }

  // POST /notes or PUT /notes/{id}
  Future<bool> save(Note note) async {
    try {
      if (note.id == null) {
        await apiPost("/notes", note.toJson());
      } else {
        await apiPut("/notes/${note.id}", note.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Note enregistrée");
      loadNotes();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /notes/{id}
  Future<void> delete(Note note) async {
    bool ok = await confirmDelete(
        context, "Supprimer les notes de ${note.matiere.codMat} ?");
    if (!ok) return;
    try {
      await apiDelete("/notes/${note.id}");
      if (!mounted) return;
      showMessage(context, "Note supprimée");
      loadNotes();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // a note is optional, but if it is typed it must be between 0 and 20
  String? checkNote(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    double? n = parseNumber(value);
    if (n == null || n < 0 || n > 20) return "Note entre 0 et 20";
    return null;
  }

  Future<void> openForm(Note? note) async {
    List<Matiere> matieres;
    try {
      matieres = await loadMatieres();
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return;
    }
    if (!mounted) return;
    if (matieres.isEmpty) {
      showMessage(context, "Ajoutez d'abord des matières", error: true);
      return;
    }
    if (note != null && !matieres.any((m) => m.codMat == note.matiere.codMat)) {
      matieres.add(note.matiere);
    }

    final formKey = GlobalKey<FormState>();
    String? codMat = note?.matiere.codMat;
    String text(double? value) => value == null ? "" : formatNumber(value);
    final tp1Controller = TextEditingController(text: text(note?.tp1));
    final tp2Controller = TextEditingController(text: text(note?.tp2));
    final dsController = TextEditingController(text: text(note?.ds));
    final examenController = TextEditingController(text: text(note?.examen));

    Widget noteField(TextEditingController controller, String label,
        {String? Function(String?)? validator}) {
      return TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        validator: validator ?? checkNote,
      );
    }

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(note == null ? "Ajouter des notes" : "Modifier les notes"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: codMat,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: "Matière"),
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
                const SizedBox(height: 8),
                const Text("Module TP : TP1 et TP2  —  Module cours : DS et Examen",
                    style: TextStyle(color: Colors.grey, fontSize: 12)),
                noteField(tp1Controller, "TP1"),
                noteField(tp2Controller, "TP2"),
                noteField(dsController, "DS"),
                noteField(
                  examenController,
                  "Examen",
                  validator: (value) {
                    String? error = checkNote(value);
                    if (error != null) return error;
                    bool hasTP = tp1Controller.text.trim().isNotEmpty ||
                        tp2Controller.text.trim().isNotEmpty;
                    bool hasCours = dsController.text.trim().isNotEmpty ||
                        examenController.text.trim().isNotEmpty;
                    if (hasTP && hasCours) {
                      return "Soit TP1/TP2, soit DS/Examen (pas les deux)";
                    }
                    if (!hasTP && !hasCours) return "Saisir au moins une note";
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
              bool ok = await save(Note(
                id: note?.id,
                nce: etudiant!.nce,
                matiere: matieres.firstWhere((m) => m.codMat == codMat),
                tp1: parseNumber(tp1Controller.text),
                tp2: parseNumber(tp2Controller.text),
                ds: parseNumber(dsController.text),
                examen: parseNumber(examenController.text),
              ));
              if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  String show(double? value) => value == null ? "-" : formatNumber(value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StudentSelector(onChanged: onStudentChanged),
          const SizedBox(height: 12),
          if (etudiant != null) ...[
            if (loading)
              const Center(child: CircularProgressIndicator())
            else if (notes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text("Aucune note pour cet étudiant")),
              )
            else
              ...notes.map((n) => Card(
                    child: ListTile(
                      leading: Icon(n.estTP ? Icons.computer : Icons.menu_book),
                      title: Text(
                          "${n.matiere.codMat} (${n.estTP ? 'TP' : 'Cours'})"),
                      subtitle: Text(n.estTP
                          ? "TP1 : ${show(n.tp1)}   TP2 : ${show(n.tp2)}"
                          : "DS : ${show(n.ds)}   Examen : ${show(n.examen)}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => openForm(n),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => delete(n),
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
          const SizedBox(height: 70),
        ],
      ),
      floatingActionButton: etudiant == null
          ? null
          : FloatingActionButton(
              onPressed: () => openForm(null),
              child: const Icon(Icons.add),
            ),
    );
  }
}
