package pl.shipping.server.config.security.dto

data class LoginDto(
    val name: String,
    val password: String,
)

data class LoginResponseDto(
    val token: String,
)

data class ResetPasswordDto(
    val name: String,
)