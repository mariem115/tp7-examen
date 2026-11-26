import 'classe.dart';

// Etudiant (NCE, Nom, Prenom, DateNais, LieuNais, #CodClass)
class Etudiant {
  String nce; // ex: "E1"
  String nom;
  String prenom;
  String dateNais; // format of the backend: "2004-01-15"
  String lieuNais;
  Classe? classe;

  Etudiant({
    required this.nce,
    required this.nom,
    required this.prenom,
    required this.dateNais,
    required this.lieuNais,
    this.classe,
  });

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        nce: json["nce"] ?? "",
        nom: json["nom"] ?? "",
        prenom: json["prenom"] ?? "",
        dateNais: json["dateNais"] ?? "",
        lieuNais: json["lieuNais"] ?? "",
        classe: json["classe"] == null ? null : Classe.fromJson(json["classe"]),
      );

  // the class is sent with its code only
  Map<String, dynamic> toJson() => {
        "nce": nce,
        "nom": nom,
        "prenom": prenom,
        "dateNais": dateNais.isEmpty ? null : dateNais,
        "lieuNais": lieuNais,
        "classe": {"codClass": classe?.codClass},
      };
}
