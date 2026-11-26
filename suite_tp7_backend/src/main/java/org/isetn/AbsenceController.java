package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/absences")
public class AbsenceController {

	@Autowired
	private AbsenceRepository absenceRepository;
	@Autowired
	private EtudiantRepository etudiantRepository;
	@Autowired
	private MatiereRepository matiereRepository;

	@GetMapping
	public List<Absence> getAll() {
		return absenceRepository.findAll();
	}

	// body: {"etudiant":{"nce":"E1"},"matiere":{"codMat":"AFCP"},"dateA":"2025-11-11","nha":1.5}
	@PostMapping
	public Absence add(@RequestBody Absence absence) {
		absence.setId(null);
		return save(absence);
	}

	@PutMapping("/{id}")
	public Absence update(@PathVariable("id") Long id, @RequestBody Absence absence) {
		if (!absenceRepository.existsById(id)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Absence introuvable");
		}
		absence.setId(id);
		return save(absence);
	}

	@DeleteMapping("/{id}")
	public void delete(@PathVariable("id") Long id) {
		absenceRepository.deleteById(id);
	}

	private Absence save(Absence absence) {
		if (absence.getEtudiant() == null || absence.getMatiere() == null || absence.getDateA() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Etudiant, matière et date sont obligatoires");
		}
		if (absence.getNha() <= 0) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "NHA doit être supérieur à 0");
		}
		absence.setEtudiant(etudiantRepository.findById(absence.getEtudiant().getNce())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Etudiant introuvable")));
		absence.setMatiere(matiereRepository.findById(absence.getMatiere().getCodMat())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Matière introuvable")));
		// (CodMat, NCE, DateA) is the key of the Absence table: it must stay unique
		Absence other = absenceRepository.findByEtudiantNceAndMatiereCodMatAndDateA(
				absence.getEtudiant().getNce(), absence.getMatiere().getCodMat(), absence.getDateA());
		if (other != null && !other.getId().equals(absence.getId())) {
			throw new ResponseStatusException(HttpStatus.CONFLICT,
					"Une absence existe déjà pour cette matière à cette date");
		}
		return absenceRepository.save(absence);
	}
}
