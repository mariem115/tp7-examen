package org.isetn;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Classe (CodClass, NomClass, NbrEtud, #CodDept)
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Classe {
	@Id @GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long codClass;
	private String nomClass;
	private int nbrEtud;
	@ManyToOne
	@JoinColumn(name = "cod_dept")
	private Departement departement;
}
