package pl.shipping.server.config.security.service

import org.springframework.security.authentication.AuthenticationManager
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken
import org.springframework.security.core.Authentication
import org.springframework.security.core.authority.SimpleGrantedAuthority
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.BearerTokenAuthenticationToken
import org.springframework.stereotype.Service
import pl.shipping.server.config.security.dto.NewPasswordDto
import pl.shipping.server.config.security.exception.AuthenticationException
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository

@Service
class AuthenticationService(
    private val tokenService: TokenService,
    private val employeeRepository: EmployeeRepository
) : AuthenticationManager {

    fun loginUser(name: String, password: String): String {
        val user = employeeRepository.findByLogin(name) ?: throw AuthenticationException("Nieprawidłowe dane logowania")

        if (user.deactivated || !tokenService.confirmPasswordWithHash(password, user.password)) {
            throw AuthenticationException("Nieprawidłowe dane logowania")
        }

        return tokenService.createToken(user)
    }

    override fun authenticate(authentication: Authentication): Authentication {
        val jwt = authentication as BearerTokenAuthenticationToken
        val user = tokenService.parseToken(jwt.token)
        val token = UsernamePasswordAuthenticationToken(user.id, "", listOf(SimpleGrantedAuthority(user.role)))
        SecurityContextHolder.getContext().authentication = token

        return token
    }

    fun resetPassword(userName: String) {
        //todo not implemented
    }

    fun setNewPassword(payload: NewPasswordDto) {
        val user = employeeRepository.findByLogin(payload.name)
            ?: throw AuthenticationException("Nieprawidłowe dane użytkownika")

        if (user.deactivated || !tokenService.confirmPasswordWithHash(payload.oldPassword, user.password)) {
            throw AuthenticationException("Nieprawidłowe dane użytkownika")
        }

        val updatedWithNewPassword = user.copy(password = TokenService.hashPassword(payload.newPassword))
        employeeRepository.save(updatedWithNewPassword);
    }
}