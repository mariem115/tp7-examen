package org.isetn;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

public interface NoteRepository extends JpaRepository<Note, Long> {
	List<Note> findByEtudiantNce(String nce);
}
