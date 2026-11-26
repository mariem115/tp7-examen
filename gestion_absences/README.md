# gestion_absences — Suite TP7 (Flutter)

Flutter app for *Suite TP7 : Gestion des absences*.
It talks to the Spring Boot backend `../suite_tp7_backend` (port 8081) with HTTP + JSON.

## Run
1. Start MySQL, then the backend (`SuiteTp7Application`).
2. Open this folder in Android Studio → `Pub get` → start an emulator → Run.
3. Login: `admin@gmail.com` / `admin`

The backend address is in `lib/api.dart` (`10.0.2.2` = your PC seen from the Android emulator).

## Structure
```
lib/
  main.dart                  app entry (opens the login screen)
  api.dart                   backend URL + GET/POST/PUT/DELETE helpers
  utils.dart                 messages, date/number formatting, delete confirmation
  models/                    one class per table (fromJson / toJson)
  widgets/student_selector.dart   Département → Classe → Étudiant lists + header
  screens/
    login_screen.dart, register_screen.dart, dashboard_screen.dart
    absence_screen.dart         Q2-Q3: lists, Nom/Prénom, absences table, + / Mettre à jour / Supprimer
    absence_stats_screen.dart   Q4-Q5: total NHA per CodMat + "Calculer" (total / semestre)
    absence_chart_screen.dart   Q6: curve of the absences per subject (fl_chart)
    grades_screen.dart          Q7: TP1 TP2 DS Exam Moyenne + moyenne générale
    departements_screen.dart, classes_screen.dart, etudiants_screen.dart,
    matieres_screen.dart, class_mat_screen.dart, notes_screen.dart, users_screen.dart
```

## Averages (Q7)
- TP module (has TP1/TP2): `(TP1 + TP2) / 2`
- Course module (DS/Examen): `DS × 0.4 + Examen × 0.6` (weights in `lib/models/note.dart`)
- Moyenne générale: average of the modules weighted by `Coef` (ClassMat)
