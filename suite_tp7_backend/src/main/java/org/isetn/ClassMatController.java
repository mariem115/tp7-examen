package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/classmats")
public class ClassMatController {

	@Autowired
	private ClassMatRepository classMatRepository;
	@Autowired
	private ClasseRepository classeRepository;
	@Autowired
	private MatiereRepository matiereRepository;

	@GetMapping
	public List<ClassMat> getAll() {
		return classMatRepository.findAll();
	}

	// body: {"matiere":{"codMat":"AFCP"},"classe":{"codClass":3},"coef":1.5,"chsm":45}
	@PostMapping
	public ClassMat add(@RequestBody ClassMat classMat) {
		classMat.setId(null);
		return save(classMat);
	}

	@PutMapping("/{id}")
	public ClassMat update(@PathVariable("id") Long id, @RequestBody ClassMat classMat) {
		if (!classMatRepository.existsById(id)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "ClassMat introuvable");
		}
		classMat.setId(id);
		return save(classMat);
	}

	@DeleteMapping("/{id}")
	public void delete(@PathVariable("id") Long id) {
		classMatRepository.deleteById(id);
	}

	private ClassMat save(ClassMat classMat) {
		if (classMat.getMatiere() == null || classMat.getClasse() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "La matière et la classe sont obligatoires");
		}
		classMat.setMatiere(matiereRepository.findById(classMat.getMatiere().getCodMat())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Matière introuvable")));
		classMat.setClasse(classeRepository.findById(classMat.getClasse().getCodClass())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Classe introuvable")));
		// the same subject can be linked only once to a class
		for (ClassMat other : classMatRepository.findByClasseCodClass(classMat.getClasse().getCodClass())) {
			if (other.getMatiere().getCodMat().equals(classMat.getMatiere().getCodMat())
					&& !other.getId().equals(classMat.getId())) {
				throw new ResponseStatusException(HttpStatus.CONFLICT, "Cette matière est déjà affectée à cette classe");
			}
		}
		return classMatRepository.save(classMat);
	}
}
