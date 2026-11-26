package org.isetn;

import javax.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

// Matière (CodMat, IntMat, Description)
@Entity
@Data
@AllArgsConstructor
@NoArgsConstructor
public class Matiere {
	@Id
	@Column(length = 20)
	private String codMat; // ex: "AFCP"
	private String intMat;
	private String description;
}
