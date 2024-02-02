package pl.shipping.server.config.security.controller


import org.springframework.web.bind.annotation.*
import pl.shipping.server.config.security.dto.LoginDto
import pl.shipping.server.config.security.dto.LoginResponseDto
import pl.shipping.server.config.security.dto.NewPasswordDto
import pl.shipping.server.config.security.dto.ResetPasswordRequestDto
import pl.shipping.server.config.security.service.AuthenticationService

@RestController
@RequestMapping("auth")
class AuthenticationController(private val authenticationService: AuthenticationService) {

    @PostMapping("login")
    fun login(@RequestBody payload: LoginDto): LoginResponseDto {
        val token = authenticationService.loginUser(payload.name, payload.password)
        return LoginResponseDto(token)
    }

    @PostMapping("password/reset")
    fun resetPassword(@RequestBody payload: ResetPasswordRequestDto) {
        authenticationService.resetPassword(payload.name)
    }

    @PutMapping("password/change")
    fun setNewPassword(@RequestBody payload: NewPasswordDto) {
        authenticationService.setNewPassword(payload)
    }
}
