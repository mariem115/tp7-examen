import 'package:flutter/material.dart';

import '../api.dart';
import '../models/classe.dart';
import '../models/etudiant.dart';
import '../utils.dart';

// CRUD of the students: /etudiants  (each student belongs to a class)
class EtudiantsScreen extends StatefulWidget {
  const EtudiantsScreen({super.key});

  @override
  State<EtudiantsScreen> createState() => _EtudiantsScreenState();
}

class _EtudiantsScreenState extends State<EtudiantsScreen> {
  List<Classe> classes = [];
  List<Etudiant> etudiants = [];
  int? codClass; // class chosen in the list at the top
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadClasses();
  }

  // GET /classes
  Future<void> loadClasses() async {
    try {
      var data = await apiGetList("/classes");
      if (!mounted) return;
      setState(() {
        classes = data.map((j) => Classe.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // GET /classes/{codClass}/etudiants
  Future<void> loadEtudiants() async {
    if (codClass == null) return;
    int selectedClass = codClass!;
    setState(() => loading = true);
    try {
      var data = await apiGetList("/classes/$selectedClass/etudiants");
      if (!mounted || codClass != selectedClass) return;
      setState(() {
        etudiants = data.map((j) => Etudiant.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // POST /etudiants (add) or PUT /etudiants/{nce} (update)
  Future<bool> save(Etudiant etudiant, bool isNew) async {
    try {
      if (isNew) {
        await apiPost("/etudiants", etudiant.toJson());
      } else {
        await apiPut("/etudiants/${etudiant.nce}", etudiant.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Étudiant enregistré");
      loadEtudiants();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /etudiants/{nce}
  Future<void> delete(Etudiant etudiant) async {
    bool ok = await confirmDelete(
        context, "Supprimer l'étudiant ${etudiant.nom} ${etudiant.prenom} ?");
    if (!ok) return;
    try {
      await apiDelete("/etudiants/${etudiant.nce}");
      if (!mounted) return;
      showMessage(context, "Étudiant supprimé");
      loadEtudiants();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(Etudiant? etudiant) {
    final formKey = GlobalKey<FormState>();
    final nceController = TextEditingController(text: etudiant?.nce ?? "");
    final nomController = TextEditingController(text: etudiant?.nom ?? "");
    final prenomController =
        TextEditingController(text: etudiant?.prenom ?? "");
    final lieuController =
        TextEditingController(text: etudiant?.lieuNais ?? "");
    String dateNais = etudiant?.dateNais ?? "";
    final dateController = TextEditingController(text: formatDate(dateNais));
    int? classeId = etudiant?.classe?.codClass ?? codClass;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
            etudiant == null ? "Ajouter un étudiant" : "Modifier l'étudiant"),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nceController,
                  // NCE is the primary key: it cannot be changed
                  enabled: etudiant == null,
                  decoration: const InputDecoration(labelText: "NCE (ex: E5)"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "NCE obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: nomController,
                  decoration: const InputDecoration(labelText: "Nom"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Nom obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: prenomController,
                  decoration: const InputDecoration(labelText: "Prénom"),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? "Prénom obligatoire"
                      : null,
                ),
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Date de naissance",
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (value) =>
                      dateNais.isEmpty ? "Date obligatoire" : null,
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: dialogContext,
                      initialDate:
                          DateTime.tryParse(dateNais) ?? DateTime(2004, 1, 1),
                      firstDate: DateTime(1980),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      dateNais = toApiDate(picked);
                      dateController.text = formatDate(dateNais);
                    }
                  },
                ),
                TextFormField(
                  controller: lieuController,
                  decoration:
                      const InputDecoration(labelText: "Lieu de naissance"),
                ),
                DropdownButtonFormField<int>(
                  initialValue: classeId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: "Classe"),
                  items: classes
                      .map((c) => DropdownMenuItem<int>(
                            value: c.codClass,
                            child: Text(c.nomClass),
                          ))
                      .toList(),
                  onChanged: (value) => classeId = value,
                  validator: (value) =>
                      value == null ? "Choisir une classe" : null,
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
                Etudiant(
                  nce: nceController.text.trim(),
                  nom: nomController.text.trim(),
                  prenom: prenomController.text.trim(),
                  dateNais: dateNais,
                  lieuNais: lieuController.text.trim(),
                  classe: classes.firstWhere((c) => c.codClass == classeId),
                ),
                etudiant == null,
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
      appBar: AppBar(title: const Text("Étudiants")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButton<int>(
              isExpanded: true,
              hint: const Text("Choisir une classe"),
              value: codClass,
              items: classes
                  .map((c) => DropdownMenuItem<int>(
                        value: c.codClass,
                        child: Text(
                            "${c.nomClass} (${c.departement?.nomDept ?? '-'})"),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  codClass = value;
                  etudiants = [];
                });
                loadEtudiants();
              },
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : codClass == null
                    ? const Center(child: Text("Choisissez une classe"))
                    : etudiants.isEmpty
                        ? const Center(child: Text("Aucun étudiant"))
                        : ListView(
                            padding: const EdgeInsets.all(8),
                            children: etudiants
                                .map((e) => Card(
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          child: Text(e.nce,
                                              style: const TextStyle(
                                                  fontSize: 12)),
                                        ),
                                        title: Text("${e.nom} ${e.prenom}"),
                                        subtitle: Text(
                                            "Né(e) le ${formatDate(e.dateNais)} à ${e.lieuNais}"),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit),
                                              onPressed: () => openForm(e),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red),
                                              onPressed: () => delete(e),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: classes.isEmpty ? null : () => openForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
