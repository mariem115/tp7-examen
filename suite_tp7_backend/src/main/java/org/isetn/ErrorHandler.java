package org.isetn;

import java.util.HashMap;
import java.util.Map;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

// Sends a clear message when a row cannot be deleted because other rows use it
// (ex: deleting a department that still has classes).
@RestControllerAdvice
public class ErrorHandler {

	@ExceptionHandler(DataIntegrityViolationException.class)
	public ResponseEntity<Map<String, String>> handle(DataIntegrityViolationException e) {
		Map<String, String> body = new HashMap<>();
		body.put("message", "Opération impossible : cet élément est utilisé par d'autres données");
		return ResponseEntity.status(HttpStatus.CONFLICT).body(body);
	}
}
