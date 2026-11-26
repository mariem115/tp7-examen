package org.isetn;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface EtudiantRepository extends JpaRepository<Etudiant, String> {
	List<Etudiant> findByClasseCodClass(Long codClass);
}
