package pl.shipping.server.config.exception

import org.springframework.http.HttpStatus
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.RestControllerAdvice
import pl.shipping.server.config.security.exception.AuthenticationException

@RestControllerAdvice
class ControllerAdvisor {

    @ExceptionHandler(AuthenticationException::class)
    fun handleAuthException(exception: AuthenticationException): ResponseEntity<String> {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(exception.message)
    }
}