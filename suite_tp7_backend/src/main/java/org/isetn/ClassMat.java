package org.isetn;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// ClassMat (#CodMat, #CodClass, Coef, CHSM)
// A simple "id" is used as primary key to keep the REST API easy to call.
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class ClassMat {
	@Id @GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;
	@ManyToOne
	@JoinColumn(name = "cod_mat")
	private Matiere matiere;
	@ManyToOne
	@JoinColumn(name = "cod_class")
	private Classe classe;
	private double coef;
	private double chsm; // charge horaire semestrielle de la matière
}
