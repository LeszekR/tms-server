package pl.shipping.server.config.security.dto

data class LoginDto(
    val name: String,
    val password: String,
)

data class LoginResponseDto(
    val token: String,
)

data class ResetPasswordRequestDto(
    val name: String,
)

data class NewPasswordDto(
    val name: String? = null,
    val oldPassword: String,
    val newPassword: String,
)