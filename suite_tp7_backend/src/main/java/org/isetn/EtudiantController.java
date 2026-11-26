package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/etudiants")
public class EtudiantController {

	@Autowired
	private EtudiantRepository etudiantRepository;
	@Autowired
	private ClasseRepository classeRepository;
	@Autowired
	private AbsenceRepository absenceRepository;
	@Autowired
	private NoteRepository noteRepository;

	@GetMapping
	public List<Etudiant> getAll() {
		return etudiantRepository.findAll();
	}

	@GetMapping("/{nce}")
	public Etudiant getOne(@PathVariable("nce") String nce) {
		return etudiantRepository.findById(nce)
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Etudiant introuvable"));
	}

	// absences of one student (sorted by date)
	@GetMapping("/{nce}/absences")
	public List<Absence> getAbsences(@PathVariable("nce") String nce) {
		return absenceRepository.findByEtudiantNceOrderByDateA(nce);
	}

	// notes of one student
	@GetMapping("/{nce}/notes")
	public List<Note> getNotes(@PathVariable("nce") String nce) {
		return noteRepository.findByEtudiantNce(nce);
	}

	// body: {"nce":"E1","nom":"Ben Foulen1","prenom":"Foulen1","dateNais":"2004-01-15",
	//        "lieuNais":"Nabeul","classe":{"codClass":3}}
	@PostMapping
	public Etudiant add(@RequestBody Etudiant etudiant) {
		if (etudiant.getNce() == null || etudiant.getNce().trim().isEmpty()) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le NCE est obligatoire");
		}
		if (etudiantRepository.existsById(etudiant.getNce())) {
			throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce NCE existe déjà");
		}
		etudiant.setClasse(findClasse(etudiant));
		return etudiantRepository.save(etudiant);
	}

	@PutMapping("/{nce}")
	public Etudiant update(@PathVariable("nce") String nce, @RequestBody Etudiant etudiant) {
		if (!etudiantRepository.existsById(nce)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Etudiant introuvable");
		}
		etudiant.setNce(nce);
		etudiant.setClasse(findClasse(etudiant));
		return etudiantRepository.save(etudiant);
	}

	@DeleteMapping("/{nce}")
	public void delete(@PathVariable("nce") String nce) {
		etudiantRepository.deleteById(nce);
	}

	private Classe findClasse(Etudiant etudiant) {
		if (etudiant.getClasse() == null || etudiant.getClasse().getCodClass() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La classe est obligatoire");
		}
		return classeRepository.findById(etudiant.getClasse().getCodClass())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Classe introuvable"));
	}
}
