package pl.shipping.server.config.security.controller


import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.config.security.dto.*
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
    fun resetPassword(@RequestBody payload: ResetPasswordRequestDto) {
        authenticationService.resetPassword(payload.name)
    }

    @PutMapping("reset")
    fun setNewPassword(@RequestBody payload: NewPasswordDto) {
        authenticationService.setNewPassword(payload)
    }
}
