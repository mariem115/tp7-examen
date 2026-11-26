package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/classes")
public class ClasseController {

	@Autowired
	private ClasseRepository classeRepository;
	@Autowired
	private DepartementRepository departementRepository;
	@Autowired
	private EtudiantRepository etudiantRepository;
	@Autowired
	private ClassMatRepository classMatRepository;

	@GetMapping
	public List<Classe> getAll() {
		return classeRepository.findAll();
	}

	// students of one class
	@GetMapping("/{codClass}/etudiants")
	public List<Etudiant> getEtudiants(@PathVariable("codClass") Long codClass) {
		return etudiantRepository.findByClasseCodClass(codClass);
	}

	// subjects (with Coef and CHSM) of one class
	@GetMapping("/{codClass}/classmats")
	public List<ClassMat> getClassMats(@PathVariable("codClass") Long codClass) {
		return classMatRepository.findByClasseCodClass(codClass);
	}

	// body: {"nomClass":"DSI33","nbrEtud":25,"departement":{"codDept":1}}
	@PostMapping
	public Classe add(@RequestBody Classe classe) {
		classe.setCodClass(null);
		classe.setDepartement(findDepartement(classe));
		return classeRepository.save(classe);
	}

	@PutMapping("/{codClass}")
	public Classe update(@PathVariable("codClass") Long codClass, @RequestBody Classe classe) {
		if (!classeRepository.existsById(codClass)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Classe introuvable");
		}
		classe.setCodClass(codClass);
		classe.setDepartement(findDepartement(classe));
		return classeRepository.save(classe);
	}

	@DeleteMapping("/{codClass}")
	public void delete(@PathVariable("codClass") Long codClass) {
		classeRepository.deleteById(codClass);
	}

	private Departement findDepartement(Classe classe) {
		if (classe.getDepartement() == null || classe.getDepartement().getCodDept() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le département est obligatoire");
		}
		return departementRepository.findById(classe.getDepartement().getCodDept())
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Département introuvable"));
	}
}
