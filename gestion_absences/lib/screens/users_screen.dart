import 'package:flutter/material.dart';

import '../api.dart';
import '../models/user.dart';
import '../utils.dart';

// CRUD of the users (accounts used to log in): /users
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<User> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  // GET /users
  Future<void> load() async {
    setState(() => loading = true);
    try {
      var data = await apiGetList("/users");
      if (!mounted) return;
      setState(() {
        users = data.map((j) => User.fromJson(j)).toList();
      });
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
    if (mounted) setState(() => loading = false);
  }

  // POST /users or PUT /users/{id}
  Future<bool> save(int? id, String email, String password) async {
    var body = {"email": email, "password": password};
    try {
      if (id == null) {
        await apiPost("/users", body);
      } else {
        await apiPut("/users/$id", body);
      }
      if (!mounted) return true;
      showMessage(context, "Utilisateur enregistré");
      load();
      return true;
    } catch (e) {
      if (mounted) showMessage(context, e.toString(), error: true);
      return false;
    }
  }

  // DELETE /users/{id}
  Future<void> delete(User user) async {
    bool ok = await confirmDelete(context, "Supprimer ${user.email} ?");
    if (!ok) return;
    try {
      await apiDelete("/users/${user.id}");
      if (!mounted) return;
      showMessage(context, "Utilisateur supprimé");
      load();
    } catch (e) {
      if (!mounted) return;
      showMessage(context, e.toString(), error: true);
    }
  }

  void openForm(User? user) {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController(text: user?.email ?? "");
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
            user == null ? "Ajouter un utilisateur" : "Modifier l'utilisateur"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (value) {
                  if (value == null || !value.contains("@")) {
                    return "Email invalide";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: user == null
                      ? "Mot de passe"
                      : "Nouveau mot de passe (vide = inchangé)",
                ),
                validator: (value) {
                  if (user == null && (value == null || value.length < 4)) {
                    return "Au moins 4 caractères";
                  }
                  return null;
                },
              ),
            ],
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
              bool ok = await save(user?.id, emailController.text.trim(),
                  passwordController.text);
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
      appBar: AppBar(title: const Text("Utilisateurs")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(8),
              children: users
                  .map((u) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(u.email),
                          subtitle: Text("Id : ${u.id}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => openForm(u),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => delete(u),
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
