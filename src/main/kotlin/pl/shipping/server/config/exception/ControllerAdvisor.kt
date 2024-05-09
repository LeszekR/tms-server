package pl.shipping.server.config.exception

import jakarta.annotation.Priority
import org.hibernate.exception.ConstraintViolationException
import org.slf4j.LoggerFactory
import org.springframework.dao.DataIntegrityViolationException
import org.springframework.http.HttpStatus
import org.springframework.http.ResponseEntity
import org.springframework.security.access.AccessDeniedException
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import pl.shipping.server.config.exception.throwables.ClientException
import pl.shipping.server.config.exception.throwables.ServerException
import pl.shipping.server.config.exception.throwables.ValidationException
import pl.shipping.server.config.security.exception.AuthenticationException

@RestControllerAdvice
class ControllerAdvisor {

    companion object {
        val logger = LoggerFactory.getLogger(ControllerAdvisor::class.java)
    }
    @ExceptionHandler(AuthenticationException::class)
    fun handleAuthException(exception: AuthenticationException): ResponseEntity<String> {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(exception.message)
    }
    @ExceptionHandler(AccessDeniedException::class)
    fun handleAuthorisationException(exception: AccessDeniedException): ResponseEntity<String> {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(exception.message)
    }

    @ExceptionHandler(DataIntegrityViolationException::class)
    fun handleJpaException(exception: DataIntegrityViolationException): ResponseEntity<String> {
        return ResponseEntity.status(HttpStatus.CONFLICT).body((exception.cause as ConstraintViolationException).sqlException.message)
    }

    @ExceptionHandler(ValidationException::class)
    fun handleValidationException(exception: ValidationException): ResponseEntity<Map<String, String>> {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(exception.fieldErrors) //TODO think about final solution
    }

    @ExceptionHandler(ClientException::class)
    fun handleException(exception: ClientException): ResponseEntity<String> {
        return ResponseEntity
            .status(HttpStatus.BAD_REQUEST)
            .body(exception.message)
    }

    @ExceptionHandler(ServerException::class)
    fun handleAuthException(exception: ServerException): ResponseEntity<String> {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(exception.message)
    }

    @Priority(2)
    @ExceptionHandler(Exception::class)
    fun handleException(exception: Exception): ResponseEntity<String> {
        logger.error("Unknown Exception", exception)
        return ResponseEntity
            .status(HttpStatus.INTERNAL_SERVER_ERROR)
            .body("Nieznany bład serwera. Skontaktuj się z administratorem")
    }
}