package pl.shipping.server.config.security.service

import org.springframework.stereotype.Service
import pl.shipping.server.config.security.exception.PasswordValidationException

@Service
class PasswordValidator {

    companion object {
        val minLength = 8
    }

    //TODO #30 extend logic to meet prod requirements
    fun validate(password: String) {
        if (password.length < minLength) {
            throw PasswordValidationException("Nowe hasło musi zawierać min $minLength znaków.")
        }
        if (!password.matches(".*\\d.*".toRegex())) {
            throw PasswordValidationException("Nowe hasło musi zawierać przynajmniej jedną cyfrę.")
        }
        if (!password.matches(".*[a-zA-Z].*".toRegex())) {
            throw PasswordValidationException("Nowe hasło musi zawierać przynajmniej jedną literę.")
        }
    }
}