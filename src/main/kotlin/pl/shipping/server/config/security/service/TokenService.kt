package pl.shipping.server.config.security.service

import org.springframework.security.crypto.bcrypt.BCrypt
import org.springframework.security.oauth2.jwt.*
import org.springframework.stereotype.Service
import pl.shipping.server.config.security.exception.AuthenticationException
import pl.shipping.server.config.security.model.TokenDetails
import pl.shipping.server.feature.user.employee.model.Employee
import java.time.Instant
import java.time.temporal.ChronoUnit

@Service
class TokenService(
    private val jwtDecoder: JwtDecoder,
    private val jwtEncoder: JwtEncoder,
) {
    fun createToken(user: Employee): String {
        val jwsHeader = JwsHeader.with { "HS256" }.build()

        val claims = JwtClaimsSet.builder()
            .issuedAt(Instant.now())
            .expiresAt(Instant.now().plus(30L, ChronoUnit.DAYS)) //todo
            .subject(user.login)
            .claim("id", user.id)
            .claim("role", user.userRole.name)
            .build()

        return jwtEncoder.encode(JwtEncoderParameters.from(jwsHeader, claims)).tokenValue
    }

    fun parseToken(token: String): TokenDetails {
        try {
            val jwt = jwtDecoder.decode(token)
            val login = jwt.subject
            val userId = jwt.claims["id"] as Long
            val role = jwt.claims["role"] as String

            return TokenDetails(userId.toInt(), login, role)
        } catch (e: Exception) {
            throw AuthenticationException("Could not parse token")
        }
    }

    fun confirmPasswordWithHash(input: String, hash: String): Boolean {
        return BCrypt.checkpw(input, hash)
    }

    companion object {


        fun hashPassword(input: String): String {
            return BCrypt.hashpw(input, BCrypt.gensalt(10))
        }
    }
}
