package org.isetn;

import java.time.LocalDate;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Etudiant (NCE, Nom, Prenom, DateNais, LieuNais, #CodClass)
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Etudiant {
	@Id
	@Column(length = 20)
	private String nce; // numéro de carte étudiant, ex: "E1"
	private String nom;
	private String prenom;
	private LocalDate dateNais; // JSON: "2003-05-10"
	private String lieuNais;
	@ManyToOne
	@JoinColumn(name = "cod_class")
	private Classe classe;
}
