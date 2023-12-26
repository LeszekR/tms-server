package pl.shipping.server.config.security.controller


import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.config.security.dto.LoginDto
import pl.shipping.server.config.security.dto.LoginResponseDto
import pl.shipping.server.config.security.dto.ResetPasswordDto
import pl.shipping.server.config.security.service.AuthenticationService

@RestController
@RequestMapping("auth")
class AuthenticationController(private val authenticationService: AuthenticationService) {

    @PostMapping("login")
    fun login(@RequestBody payload: LoginDto): LoginResponseDto {
        val token = authenticationService.loginUser(payload.name, payload.password)
        return LoginResponseDto(token)
    }

    @PostMapping("reset")
    fun resetPassword(@RequestBody payload: ResetPasswordDto) {
        authenticationService.resetPassword(payload.name)
    }
}
