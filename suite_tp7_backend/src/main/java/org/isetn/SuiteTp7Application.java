package org.isetn;

import java.time.LocalDate;
import java.util.TimeZone;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class SuiteTp7Application implements CommandLineRunner {

	@Autowired
	private DepartementRepository departementRepository;
	@Autowired
	private ClasseRepository classeRepository;
	@Autowired
	private EtudiantRepository etudiantRepository;
	@Autowired
	private MatiereRepository matiereRepository;
	@Autowired
	private ClassMatRepository classMatRepository;
	@Autowired
	private AbsenceRepository absenceRepository;
	@Autowired
	private NoteRepository noteRepository;
	@Autowired
	private UserRepository userRepository;

	public static void main(String[] args) {
		// Same time zone as "serverTimezone=UTC" in application.properties,
		// otherwise dates (DateA, DateNais) are saved one day earlier in Tunisia (UTC+1)
		TimeZone.setDefault(TimeZone.getTimeZone("UTC"));
		SpringApplication.run(SuiteTp7Application.class, args);
	}

	// Test data (same example as the PDF of the TP).
	// It is inserted only when the database is empty.
	@Override
	public void run(String... args) throws Exception {
		if (departementRepository.count() > 0) {
			return;
		}

		userRepository.save(new User(null, "admin@gmail.com", "admin"));

		Departement ti = departementRepository.save(new Departement(null, "TI"));
		Departement gm = departementRepository.save(new Departement(null, "GM"));

		Classe dsi31 = classeRepository.save(new Classe(null, "DSI31", 24, ti));
		Classe dsi32 = classeRepository.save(new Classe(null, "DSI32", 26, ti));
		Classe dsi33 = classeRepository.save(new Classe(null, "DSI33", 25, ti));
		classeRepository.save(new Classe(null, "GM31", 22, gm));

		Etudiant e1 = etudiantRepository.save(new Etudiant("E1", "Ben Foulen1", "Foulen1", LocalDate.of(2004, 1, 15), "Nabeul", dsi33));
		Etudiant e2 = etudiantRepository.save(new Etudiant("E2", "Ben Foulen2", "Foulen2", LocalDate.of(2004, 6, 3), "Tunis", dsi33));
		etudiantRepository.save(new Etudiant("E3", "Ben Ali", "Ali", LocalDate.of(2003, 9, 21), "Sousse", dsi31));
		etudiantRepository.save(new Etudiant("E4", "Ben Ahmed", "Samia", LocalDate.of(2004, 3, 8), "Sfax", dsi32));

		Matiere afcp = matiereRepository.save(new Matiere("AFCP", "Atelier Framework Cross-Platform", "Module TP (Flutter)"));
		Matiere soa = matiereRepository.save(new Matiere("SOA", "Architecture Orientée Services", "Module cours"));
		Matiere ang = matiereRepository.save(new Matiere("ANG", "Anglais", "Module cours"));

		classMatRepository.save(new ClassMat(null, afcp, dsi33, 1.5, 45));
		classMatRepository.save(new ClassMat(null, soa, dsi33, 2, 42));
		classMatRepository.save(new ClassMat(null, ang, dsi33, 1, 21));
		classMatRepository.save(new ClassMat(null, afcp, dsi31, 1.5, 45));
		classMatRepository.save(new ClassMat(null, soa, dsi32, 2, 42));

		// absences of E1 (PDF example): AFCP = 6h, SOA = 7.5h, total = 13.5h
		absenceRepository.save(new Absence(null, afcp, e1, LocalDate.of(2025, 11, 11), 1.5));
		absenceRepository.save(new Absence(null, afcp, e1, LocalDate.of(2025, 10, 4), 4.5));
		absenceRepository.save(new Absence(null, soa, e1, LocalDate.of(2025, 10, 20), 1.5));
		absenceRepository.save(new Absence(null, soa, e1, LocalDate.of(2025, 10, 23), 3));
		absenceRepository.save(new Absence(null, soa, e1, LocalDate.of(2025, 10, 16), 3));
		absenceRepository.save(new Absence(null, ang, e2, LocalDate.of(2025, 10, 9), 1.5));

		// AFCP is a TP module (TP1, TP2); SOA and ANG are course modules (DS, Examen)
		noteRepository.save(new Note(null, e1, afcp, 14.0, 16.0, null, null));
		noteRepository.save(new Note(null, e1, soa, null, null, 12.0, 10.0));
		noteRepository.save(new Note(null, e1, ang, null, null, 15.0, 13.0));
		noteRepository.save(new Note(null, e2, afcp, 11.0, 13.5, null, null));
		noteRepository.save(new Note(null, e2, soa, null, null, 9.0, 12.0));
	}
}
