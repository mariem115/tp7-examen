// Matière (CodMat, IntMat, Description)
class Matiere {
  String codMat; // ex: "AFCP"
  String intMat;
  String description;

  Matiere({
    required this.codMat,
    required this.intMat,
    required this.description,
  });

  factory Matiere.fromJson(Map<String, dynamic> json) => Matiere(
        codMat: json["codMat"] ?? "",
        intMat: json["intMat"] ?? "",
        description: json["description"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "codMat": codMat,
        "intMat": intMat,
        "description": description,
      };
}
