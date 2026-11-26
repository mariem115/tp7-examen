package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/matieres")
public class MatiereController {

	@Autowired
	private MatiereRepository matiereRepository;

	@GetMapping
	public List<Matiere> getAll() {
		return matiereRepository.findAll();
	}

	// body: {"codMat":"AFCP","intMat":"Atelier Framework Cross-Platform","description":"..."}
	@PostMapping
	public Matiere add(@RequestBody Matiere matiere) {
		if (matiere.getCodMat() == null || matiere.getCodMat().trim().isEmpty()) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le code matière est obligatoire");
		}
		if (matiereRepository.existsById(matiere.getCodMat())) {
			throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce code matière existe déjà");
		}
		return matiereRepository.save(matiere);
	}

	@PutMapping("/{codMat}")
	public Matiere update(@PathVariable("codMat") String codMat, @RequestBody Matiere matiere) {
		if (!matiereRepository.existsById(codMat)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Matière introuvable");
		}
		matiere.setCodMat(codMat);
		return matiereRepository.save(matiere);
	}

	@DeleteMapping("/{codMat}")
	public void delete(@PathVariable("codMat") String codMat) {
		matiereRepository.deleteById(codMat);
	}
}
