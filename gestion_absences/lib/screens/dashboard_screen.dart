import 'package:flutter/material.dart';

import '../models/user.dart';
import 'absence_chart_screen.dart';
import 'absence_screen.dart';
import 'absence_stats_screen.dart';
import 'class_averages_screen.dart';
import 'class_mat_screen.dart';
import 'classes_screen.dart';
import 'departements_screen.dart';
import 'etudiants_screen.dart';
import 'grades_screen.dart';
import 'login_screen.dart';
import 'matieres_screen.dart';
import 'notes_screen.dart';
import 'top_absences_screen.dart';
import 'users_screen.dart';

class DashboardScreen extends StatelessWidget {
  final User user;
  const DashboardScreen({super.key, required this.user});

  void open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget menuItem(
      BuildContext context, IconData icon, String title, Widget screen) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(context, screen),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de bord"),
        actions: [
          IconButton(
            tooltip: "Déconnexion",
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text("Bienvenue ${user.email}"),
          sectionTitle("Absences et notes"),
          menuItem(context, Icons.event_busy, "Gestion des absences",
              const AbsenceScreen()),
          menuItem(context, Icons.calculate, "Statistiques des absences",
              const AbsenceStatsScreen()),
          menuItem(context, Icons.show_chart, "Courbe des absences",
              const AbsenceChartScreen()),
          menuItem(context, Icons.grade, "Moyennes de l'étudiant",
              const GradesScreen()),
          sectionTitle("Examen TP"),
          menuItem(context, Icons.groups, "Moyennes d'une classe",
              const ClassAveragesScreen()),
          menuItem(context, Icons.leaderboard, "Top 3 modules (absences)",
              const TopAbsencesScreen()),
          sectionTitle("Gestion des données"),
          menuItem(context, Icons.apartment, "Départements",
              const DepartementsScreen()),
          menuItem(context, Icons.class_, "Classes", const ClassesScreen()),
          menuItem(context, Icons.person, "Étudiants", const EtudiantsScreen()),
          menuItem(context, Icons.book, "Matières", const MatieresScreen()),
          menuItem(context, Icons.link, "Matières par classe (ClassMat)",
              const ClassMatScreen()),
          menuItem(context, Icons.edit_note, "Notes", const NotesScreen()),
          menuItem(context, Icons.manage_accounts, "Utilisateurs",
              const UsersScreen()),
        ],
      ),
    );
  }
}
