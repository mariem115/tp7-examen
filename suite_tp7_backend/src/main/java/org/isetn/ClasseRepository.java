package org.isetn;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface ClasseRepository extends JpaRepository<Classe, Long> {
	List<Classe> findByDepartementCodDept(Long codDept);
}
