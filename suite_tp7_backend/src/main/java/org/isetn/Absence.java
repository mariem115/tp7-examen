package org.isetn;

import java.time.LocalDate;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Absence (#CodMat, #NCE, DateA, NHA)
// A simple "id" is used as primary key; the controller checks that
// (CodMat, NCE, DateA) stays unique.
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Absence {
	@Id @GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;
	@ManyToOne
	@JoinColumn(name = "cod_mat")
	private Matiere matiere;
	@ManyToOne
	@JoinColumn(name = "nce")
	private Etudiant etudiant;
	private LocalDate dateA;
	private double nha; // nombre d'heures d'absence
}
