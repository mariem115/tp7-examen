import 'package:flutter/material.dart';

import '../api.dart';
import '../models/departement.dart';
import '../utils.dart';

// CRUD of the departments: /departements
class DepartementsScreen extends StatefulWidget {
  const DepartementsScreen({super.key});

  @override
  State<DepartementsScreen> createState() => _DepartementsScreenState();
}

class _DepartementsScreenState extends State<DepartementsScreen> {
  List<Departement> departements = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  // GET /departements
  Future<void> load() async {
    setState(() => loading = true);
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
    if (mounted) setState(() => loading = false);
  }

  // POST /departements or PUT /departements/{codDept}
  Future<bool> save(Departement departement) async {
    try {
      if (departement.codDept == null) {
        await apiPost("/departements", departement.toJson());
      } else {
        await apiPut(
            "/departements/${departement.codDept}", departement.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Département enregistré");
      load();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /departements/{codDept}
  Future<void> delete(Departement departement) async {
    bool ok = await confirmDelete(
        context, "Supprimer le département ${departement.nomDept} ?");
    if (!ok) return;
    try {
      await apiDelete("/departements/${departement.codDept}");
      if (!mounted) return;
      showMessage(context, "Département supprimé");
      load();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(Departement? departement) {
    final formKey = GlobalKey<FormState>();
    final nomController =
        TextEditingController(text: departement?.nomDept ?? "");

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(departement == null
            ? "Ajouter un département"
            : "Modifier le département"),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nomController,
            decoration: const InputDecoration(labelText: "Nom (NomDept)"),
            validator: (value) => value == null || value.trim().isEmpty
                ? "Nom obligatoire"
                : null,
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
              bool ok = await save(Departement(
                codDept: departement?.codDept,
                nomDept: nomController.text.trim(),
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
      appBar: AppBar(title: const Text("Départements")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : departements.isEmpty
              ? const Center(child: Text("Aucun département"))
              : ListView(
                  padding: const EdgeInsets.all(8),
                  children: departements
                      .map((d) => Card(
                            child: ListTile(
                              leading: const Icon(Icons.apartment),
                              title: Text(d.nomDept),
                              subtitle: Text("CodDept : ${d.codDept}"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => openForm(d),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => delete(d),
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
