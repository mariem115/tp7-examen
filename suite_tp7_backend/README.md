# suite_tp7_backend — Gestion des absences (Spring Boot)

Updated copy of `Scolarite_Springboot` for *Suite TP7*.
Entities: Departement, Classe, Etudiant, Matiere, ClassMat, Absence, Note, User.

## Run
1. Start MySQL (XAMPP / WAMP), user `root`, empty password.
   The database `scol_absences` is created automatically.
2. Open this folder in IntelliJ / Eclipse / VS Code and run `SuiteTp7Application`
   (or `mvn spring-boot:run`). Server: http://localhost:8081
3. Test data (PDF example) is inserted at every start. Login: admin@gmail.com / admin

## REST API (plain JSON)
| Method | URL | Body example |
|---|---|---|
| POST | /register, /login | {"email":"a@b.com","password":"x"} |
| GET, POST | /users | |
| PUT, DELETE | /users/{id} | |
| GET, POST | /departements | {"nomDept":"TI"} |
| PUT, DELETE | /departements/{codDept} | |
| GET | /departements/{codDept}/classes | |
| GET, POST | /classes | {"nomClass":"DSI33","nbrEtud":25,"departement":{"codDept":1}} |
| PUT, DELETE | /classes/{codClass} | |
| GET | /classes/{codClass}/etudiants | |
| GET | /classes/{codClass}/classmats | |
| GET, POST | /etudiants | {"nce":"E1","nom":"..","prenom":"..","dateNais":"2004-01-15","lieuNais":"..","classe":{"codClass":3}} |
| GET, PUT, DELETE | /etudiants/{nce} | |
| GET | /etudiants/{nce}/absences | |
| GET | /etudiants/{nce}/notes | |
| GET, POST | /matieres | {"codMat":"AFCP","intMat":"..","description":".."} |
| PUT, DELETE | /matieres/{codMat} | |
| GET, POST | /classmats | {"matiere":{"codMat":"AFCP"},"classe":{"codClass":3},"coef":1.5,"chsm":45} |
| PUT, DELETE | /classmats/{id} | |
| GET, POST | /absences | {"etudiant":{"nce":"E1"},"matiere":{"codMat":"AFCP"},"dateA":"2025-11-11","nha":1.5} |
| PUT, DELETE | /absences/{id} | |
| GET, POST | /notes | {"etudiant":{"nce":"E1"},"matiere":{"codMat":"SOA"},"ds":12,"examen":10} |
| PUT, DELETE | /notes/{id} | |

Errors are returned with an HTTP code (400, 401, 404, 409) and a JSON `"message"`.
