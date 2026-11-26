package org.isetn;

import java.time.LocalDate;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface AbsenceRepository extends JpaRepository<Absence, Long> {
	List<Absence> findByEtudiantNceOrderByDateA(String nce);

	Absence findByEtudiantNceAndMatiereCodMatAndDateA(String nce, String codMat, LocalDate dateA);
}
