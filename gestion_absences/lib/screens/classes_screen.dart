import 'package:flutter/material.dart';

import '../api.dart';
import '../models/classe.dart';
import '../models/departement.dart';
import '../utils.dart';

// CRUD of the classes: /classes  (each class belongs to a department)
class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  List<Classe> classes = [];
  List<Departement> departements = []; // for the dropdown of the form
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  // GET /classes and GET /departements
  Future<void> load() async {
    setState(() => loading = true);
    try {
      var classesData = await apiGetList("/classes");
      var departementsData = await apiGetList("/departements");
      if (!mounted) return;
      setState(() {
        classes = classesData.map((j) => Classe.fromJson(j)).toList();
        departements =
            departementsData.map((j) => Departement.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // POST /classes or PUT /classes/{codClass}
  Future<bool> save(Classe classe) async {
    try {
      if (classe.codClass == null) {
        await apiPost("/classes", classe.toJson());
      } else {
        await apiPut("/classes/${classe.codClass}", classe.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Classe enregistrée");
      load();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /classes/{codClass}
  Future<void> delete(Classe classe) async {
    bool ok =
        await confirmDelete(context, "Supprimer la classe ${classe.nomClass} ?");
    if (!ok) return;
    try {
      await apiDelete("/classes/${classe.codClass}");
      if (!mounted) return;
      showMessage(context, "Classe supprimée");
      load();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(Classe? classe) {
    if (departements.isEmpty) {
      showMessage(context, "Ajoutez d'abord un département", error: true);
      return;
    }
    final formKey = GlobalKey<FormState>();
    final nomController = TextEditingController(text: classe?.nomClass ?? "");
    final nbrController =
        TextEditingController(text: classe == null ? "" : "${classe.nbrEtud}");
    int? codDept = classe?.departement?.codDept;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(classe == null ? "Ajouter une classe" : "Modifier la classe"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomController,
                  decoration: const InputDecoration(labelText: "Nom (NomClass)"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Nom obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: nbrController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: "Nombre d'étudiants (NbrEtud)"),
                  validator: (value) {
                    int? n = int.tryParse(value ?? "");
                    if (n == null || n < 0) return "Nombre entier obligatoire";
                    return null;
                  },
                ),
                DropdownButtonFormField<int>(
                  initialValue: codDept,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: "Département"),
                  items: departements
                      .map((d) => DropdownMenuItem<int>(
                            value: d.codDept,
                            child: Text(d.nomDept),
                          ))
                      .toList(),
                  onChanged: (value) => codDept = value,
                  validator: (value) =>
                      value == null ? "Choisir un département" : null,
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
              bool ok = await save(Classe(
                codClass: classe?.codClass,
                nomClass: nomController.text.trim(),
                nbrEtud: int.parse(nbrController.text),
                departement: departements.firstWhere((d) => d.codDept == codDept),
              ));
              if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text("Enregistrer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Classes")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : classes.isEmpty
              ? const Center(child: Text("Aucune classe"))
              : ListView(
                  padding: const EdgeInsets.all(8),
                  children: classes
                      .map((c) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.class_),
                              title: Text(c.nomClass),
                              subtitle: Text(
                                  "Département : ${c.departement?.nomDept ?? '-'}"
                                  "  •  ${c.nbrEtud} étudiants"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => openForm(c),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => delete(c),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
