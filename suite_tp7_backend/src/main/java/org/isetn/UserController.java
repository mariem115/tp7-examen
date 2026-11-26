package org.isetn;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin("*")
public class UserController {

	@Autowired
	private UserRepository userRepository;

	// body: {"email":"...","password":"..."}
	@PostMapping("/register")
	public User register(@RequestBody User user) {
		user.setId(null);
		return save(user);
	}

	// body: {"email":"...","password":"..."}  -> 401 if wrong
	@PostMapping("/login")
	public User login(@RequestBody User user) {
		User found = userRepository.findByEmailAndPassword(user.getEmail(), user.getPassword());
		if (found == null) {
			throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect");
		}
		return found;
	}

	@GetMapping("/users")
	public List<User> getAll() {
		return userRepository.findAll();
	}

	@PostMapping("/users")
	public User add(@RequestBody User user) {
		user.setId(null);
		return save(user);
	}

	// if "password" is empty, the old password is kept
	@PutMapping("/users/{id}")
	public User update(@PathVariable("id") Integer id, @RequestBody User user) {
		User old = userRepository.findById(id)
				.orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));
		user.setId(id);
		if (user.getPassword() == null || user.getPassword().isEmpty()) {
			user.setPassword(old.getPassword());
		}
		return save(user);
	}

	@DeleteMapping("/users/{id}")
	public void delete(@PathVariable("id") Integer id) {
		userRepository.deleteById(id);
	}

	private User save(User user) {
		if (user.getEmail() == null || user.getEmail().trim().isEmpty()
				|| user.getPassword() == null || user.getPassword().isEmpty()) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Email et mot de passe obligatoires");
		}
		User other = userRepository.findByEmail(user.getEmail());
		if (other != null && !other.getId().equals(user.getId())) {
			throw new ResponseStatusException(HttpStatus.CONFLICT, "Cet email est déjà utilisé");
		}
		return userRepository.save(user);
	}
}
