package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
@RequestMapping("/departements")
public class DepartementController {

	@Autowired
	private DepartementRepository departementRepository;
	@Autowired
	private ClasseRepository classeRepository;

	@GetMapping
	public List<Departement> getAll() {
		return departementRepository.findAll();
	}

	// classes of one department
	@GetMapping("/{codDept}/classes")
	public List<Classe> getClasses(@PathVariable("codDept") Long codDept) {
		return classeRepository.findByDepartementCodDept(codDept);
	}

	@PostMapping
	public Departement add(@RequestBody Departement departement) {
		departement.setCodDept(null);
		return departementRepository.save(departement);
	}

	@PutMapping("/{codDept}")
	public Departement update(@PathVariable("codDept") Long codDept, @RequestBody Departement departement) {
		if (!departementRepository.existsById(codDept)) {
			throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Département introuvable");
		}
		departement.setCodDept(codDept);
		return departementRepository.save(departement);
	}

	@DeleteMapping("/{codDept}")
	public void delete(@PathVariable("codDept") Long codDept) {
		departementRepository.deleteById(codDept);
	}
}
