package pl.shipping.server.config.security.service

import jakarta.annotation.PostConstruct
import org.springframework.data.repository.findByIdOrNull
import org.springframework.security.authentication.AnonymousAuthenticationToken
import org.springframework.security.authentication.AuthenticationManager
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken
import org.springframework.security.core.Authentication
import org.springframework.security.core.authority.SimpleGrantedAuthority
import org.springframework.security.core.context.SecurityContextHolder
import org.springframework.security.oauth2.server.resource.authentication.BearerTokenAuthenticationToken
import org.springframework.stereotype.Service
import pl.shipping.server.config.security.dto.NewPasswordDto
import pl.shipping.server.config.security.exception.AuthenticationException
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.messaging.service.MailService
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository
import java.util.*

@Service
class AuthenticationService(
    private val tokenService: TokenService,
    private val employeeRepository: EmployeeRepository,
    private val userPermissionRepository: UserPermissionRepository,
    private val passwordValidator: PasswordValidator,
    private val mailService: MailService,
) : AuthenticationManager {

    companion object {
        fun isAuthenticated(): Boolean {
           return SecurityContextHolder.getContext().authentication !is AnonymousAuthenticationToken
        }

        fun getAuthDetails(): UsernamePasswordAuthenticationToken {
            return SecurityContextHolder.getContext().authentication as UsernamePasswordAuthenticationToken
        }
    }

    @PostConstruct
    private fun checkExistingRoles() {
        UserRole.values().forEach { role ->
            val permission = userPermissionRepository.findByRole(role)
            permission ?: userPermissionRepository.save(UserPermission(role = role))
        }
    }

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
        val token = UsernamePasswordAuthenticationToken(user.id, user.login, listOf(SimpleGrantedAuthority(user.role)))
        SecurityContextHolder.getContext().authentication = token

        return token
    }

    fun resetPassword(userName: String) {
        val user = employeeRepository.findByLogin(userName) ?: return

        val temporaryPassword = UUID.randomUUID()
        employeeRepository.save(user.copy(password = TokenService.hashPassword(temporaryPassword.toString())))

        mailService.sendMail(user.email, "Reset hasła", "Twoje hasło tymczasowe to: $temporaryPassword")
    }

    fun setNewPassword(payload: NewPasswordDto) {
        val user = if (isAuthenticated()) employeeRepository.findByIdOrNull(getAuthDetails().principal as Int)
        else payload.name?.let { employeeRepository.findByLogin(it) }

        if (user == null || user.deactivated || !tokenService.confirmPasswordWithHash(payload.oldPassword, user.password)) {
            throw AuthenticationException("Nieprawidłowe dane użytkownika")
        }

        passwordValidator.validate(payload.newPassword)

        val updatedWithNewPassword = user.copy(password = TokenService.hashPassword(payload.newPassword))
        employeeRepository.save(updatedWithNewPassword)
    }
}