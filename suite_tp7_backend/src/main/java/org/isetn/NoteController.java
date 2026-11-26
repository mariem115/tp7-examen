package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/notes")
public class NoteController {

	@Autowired
	private NoteRepository noteRepository;
	@Autowired
	private EtudiantRepository etudiantRepository;
	@Autowired
	private MatiereRepository matiereRepository;

	@GetMapping
	public List<Note> getAll() {
		return noteRepository.findAll();
	}

	// body: {"etudiant":{"nce":"E1"},"matiere":{"codMat":"AFCP"},"tp1":14,"tp2":16,"ds":null,"examen":null}
	@PostMapping
	public Note add(@RequestBody Note note) {
		note.setId(null);
		return save(note);
	}

	@PutMapping("/{id}")
	public Note update(@PathVariable("id") Long id, @RequestBody Note note) {
		if (!noteRepository.existsById(id)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Note introuvable");
		}
		note.setId(id);
		return save(note);
	}

	@DeleteMapping("/{id}")
	public void delete(@PathVariable("id") Long id) {
		noteRepository.deleteById(id);
	}

	private Note save(Note note) {
		if (note.getEtudiant() == null || note.getMatiere() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "L'étudiant et la matière sont obligatoires");
		}
		note.setEtudiant(etudiantRepository.findById(note.getEtudiant().getNce())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Etudiant introuvable")));
		note.setMatiere(matiereRepository.findById(note.getMatiere().getCodMat())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Matière introuvable")));
		// (NCE, CodMat) is the key of the Note table: one line per student and subject
		for (Note other : noteRepository.findByEtudiantNce(note.getEtudiant().getNce())) {
			if (other.getMatiere().getCodMat().equals(note.getMatiere().getCodMat())
					&& !other.getId().equals(note.getId())) {
				throw new ResponseStatusException(HttpStatus.CONFLICT, "Cet étudiant a déjà une note dans cette matière");
			}
		}
		return noteRepository.save(note);
	}
}
