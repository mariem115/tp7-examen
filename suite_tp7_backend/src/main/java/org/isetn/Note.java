package org.isetn;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Note (#NCE, #CodMat, TP1, TP2, DS, Examen)
// A TP module has TP1 and TP2, a course module has DS and Examen
// (the unused notes stay null).
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Note {
	@Id @GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;
	@ManyToOne
	@JoinColumn(name = "nce")
	private Etudiant etudiant;
	@ManyToOne
	@JoinColumn(name = "cod_mat")
	private Matiere matiere;
	private Double tp1;
	private Double tp2;
	private Double ds;
	private Double examen;
}
