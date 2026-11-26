import 'package:flutter/material.dart';

import '../api.dart';
import '../models/matiere.dart';
import '../utils.dart';

// CRUD of the subjects: /matieres
class MatieresScreen extends StatefulWidget {
  const MatieresScreen({super.key});

  @override
  State<MatieresScreen> createState() => _MatieresScreenState();
}

class _MatieresScreenState extends State<MatieresScreen> {
  List<Matiere> matieres = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  // GET /matieres
  Future<void> load() async {
    setState(() => loading = true);
    try {
      var data = await apiGetList("/matieres");
      if (!mounted) return;
      setState(() {
        matieres = data.map((j) => Matiere.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // POST /matieres (add) or PUT /matieres/{codMat} (update)
  Future<bool> save(Matiere matiere, bool isNew) async {
    try {
      if (isNew) {
        await apiPost("/matieres", matiere.toJson());
      } else {
        await apiPut("/matieres/${matiere.codMat}", matiere.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Matière enregistrée");
      load();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /matieres/{codMat}
  Future<void> delete(Matiere matiere) async {
    bool ok =
        await confirmDelete(context, "Supprimer la matière ${matiere.codMat} ?");
    if (!ok) return;
    try {
      await apiDelete("/matieres/${matiere.codMat}");
      if (!mounted) return;
      showMessage(context, "Matière supprimée");
      load();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(Matiere? matiere) {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController(text: matiere?.codMat ?? "");
    final intituleController =
        TextEditingController(text: matiere?.intMat ?? "");
    final descriptionController =
        TextEditingController(text: matiere?.description ?? "");

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title:
            Text(matiere == null ? "Ajouter une matière" : "Modifier la matière"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: codeController,
                  // CodMat is the primary key: it cannot be changed
                  enabled: matiere == null,
                  decoration:
                      const InputDecoration(labelText: "Code (CodMat, ex: SOA)"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Code obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: intituleController,
                  decoration:
                      const InputDecoration(labelText: "Intitulé (IntMat)"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Intitulé obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: "Description"),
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
              bool ok = await save(
                Matiere(
                  codMat: codeController.text.trim(),
                  intMat: intituleController.text.trim(),
                  description: descriptionController.text.trim(),
                ),
                matiere == null,
              );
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
      appBar: AppBar(title: const Text("Matières")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : matieres.isEmpty
              ? const Center(child: Text("Aucune matière"))
              : ListView(
                  padding: const EdgeInsets.all(8),
                  children: matieres
                      .map((m) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.book),
                              title: Text("${m.codMat} - ${m.intMat}"),
                              subtitle: Text(m.description),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => openForm(m),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => delete(m),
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
