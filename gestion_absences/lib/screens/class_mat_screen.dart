import 'package:flutter/material.dart';

import '../api.dart';
import '../models/class_mat.dart';
import '../models/classe.dart';
import '../models/matiere.dart';
import '../utils.dart';

// CRUD of ClassMat: the subjects of a class with their Coef and CHSM
class ClassMatScreen extends StatefulWidget {
  const ClassMatScreen({super.key});

  @override
  State<ClassMatScreen> createState() => _ClassMatScreenState();
}

class _ClassMatScreenState extends State<ClassMatScreen> {
  List<Classe> classes = [];
  List<Matiere> matieres = []; // for the dropdown of the form
  List<ClassMat> classMats = [];
  int? codClass; // class chosen in the list at the top
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadLists();
  }

  // GET /classes and GET /matieres
  Future<void> loadLists() async {
    try {
      var classesData = await apiGetList("/classes");
      var matieresData = await apiGetList("/matieres");
      if (!mounted) return;
      setState(() {
        classes = classesData.map((j) => Classe.fromJson(j)).toList();
        matieres = matieresData.map((j) => Matiere.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  // GET /classes/{codClass}/classmats
  Future<void> loadClassMats() async {
    if (codClass == null) return;
    int selectedClass = codClass!;
    setState(() => loading = true);
    try {
      var data = await apiGetList("/classes/$selectedClass/classmats");
      if (!mounted || codClass != selectedClass) return;
      setState(() {
        classMats = data.map((j) => ClassMat.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // POST /classmats or PUT /classmats/{id}
  Future<bool> save(ClassMat classMat) async {
    try {
      if (classMat.id == null) {
        await apiPost("/classmats", classMat.toJson());
      } else {
        await apiPut("/classmats/${classMat.id}", classMat.toJson());
      }
      if (!mounted) return true;
      showMessage(context, "Matière de la classe enregistrée");
      loadClassMats();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /classmats/{id}
  Future<void> delete(ClassMat classMat) async {
    bool ok = await confirmDelete(context,
        "Retirer ${classMat.matiere.codMat} de la classe ${classMat.classe.nomClass} ?");
    if (!ok) return;
    try {
      await apiDelete("/classmats/${classMat.id}");
      if (!mounted) return;
      showMessage(context, "Supprimé");
      loadClassMats();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(ClassMat? classMat) {
    if (matieres.isEmpty) {
      showMessage(context, "Ajoutez d'abord des matières", error: true);
      return;
    }
    final formKey = GlobalKey<FormState>();
    String? codMat = classMat?.matiere.codMat;
    final coefController = TextEditingController(
        text: classMat == null ? "" : formatNumber(classMat.coef));
    final chsmController = TextEditingController(
        text: classMat == null ? "" : formatNumber(classMat.chsm));
    Classe classe = classes.firstWhere((c) => c.codClass == codClass);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Matière de la classe ${classe.nomClass}"),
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
                TextFormField(
                  controller: coefController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: "Coefficient"),
                  validator: (value) {
                    double? n = parseNumber(value ?? "");
                    if (n == null || n <= 0) return "Coefficient > 0";
                    return null;
                  },
                ),
                TextFormField(
                  controller: chsmController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: "Charge horaire semestrielle (CHSM)"),
                  validator: (value) {
                    double? n = parseNumber(value ?? "");
                    if (n == null || n <= 0) return "Nombre d'heures > 0";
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
              bool ok = await save(ClassMat(
                id: classMat?.id,
                matiere: matieres.firstWhere((m) => m.codMat == codMat),
                classe: classe,
                coef: parseNumber(coefController.text)!,
                chsm: parseNumber(chsmController.text)!,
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
      appBar: AppBar(title: const Text("Matières par classe")),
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
                        child: Text(c.nomClass),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  codClass = value;
                  classMats = [];
                });
                loadClassMats();
              },
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : codClass == null
                    ? const Center(child: Text("Choisissez une classe"))
                    : classMats.isEmpty
                        ? const Center(
                            child: Text("Aucune matière pour cette classe"))
                        : ListView(
                            padding: const EdgeInsets.all(8),
                            children: classMats
                                .map((cm) => Card(
                                      child: ListTile(
                                        leading: const Icon(Icons.link),
                                        title: Text(
                                            "${cm.matiere.codMat} - ${cm.matiere.intMat}"),
                                        subtitle: Text(
                                            "Coef : ${formatNumber(cm.coef)}  •  CHSM : ${formatNumber(cm.chsm)} h"),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit),
                                              onPressed: () => openForm(cm),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red),
                                              onPressed: () => delete(cm),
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
        onPressed: codClass == null ? null : () => openForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
