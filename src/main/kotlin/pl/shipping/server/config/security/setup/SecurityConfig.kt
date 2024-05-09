package pl.shipping.server.config.security.setup

import org.springframework.beans.factory.annotation.Value
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.security.config.Customizer
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity
import org.springframework.security.config.annotation.web.builders.HttpSecurity
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity
import org.springframework.security.config.http.SessionCreationPolicy
import org.springframework.security.web.SecurityFilterChain
import org.springframework.web.cors.CorsConfiguration
import org.springframework.web.cors.CorsConfigurationSource
import org.springframework.web.cors.UrlBasedCorsConfigurationSource
import pl.shipping.server.config.security.service.AuthenticationService

@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true, securedEnabled = true, jsr250Enabled = true)
class SecurityConfig {

    @Bean
    fun securityFilterChain(
        @Value("\${springdoc.swagger-ui.path}")
        swaggerPath: String,
        http: HttpSecurity,
        authenticationService: AuthenticationService,
        corsConfigurationSource: CorsConfigurationSource
    ): SecurityFilterChain {

        http.authorizeHttpRequests { it
                .requestMatchers("/auth/**", swaggerPath, "/swagger-ui/**", "/v3/api-docs/**").permitAll()
                .requestMatchers("/**").authenticated()
        }
        http.oauth2ResourceServer {  it.jwt(Customizer.withDefaults()) }
        http.authenticationManager(authenticationService)
        http.sessionManagement { it.sessionCreationPolicy(SessionCreationPolicy.STATELESS) }

        http.cors { it.configurationSource(corsConfigurationSource) }
        //todo #30 turned off for poc development consider updating before going live
        http.headers { it.disable() }
        http.csrf { it.disable() }
        return http.build()
    }

    @Bean
    fun corsConfigurationSource(@Value("\${security.origin}") origins: Array<String>): CorsConfigurationSource {
        val configuration = CorsConfiguration()
        configuration.allowedOrigins = origins.asList()
        configuration.allowedMethods = listOf("GET", "POST", "PUT", "DELETE")
        configuration.allowedHeaders = listOf("authorization", "content-type")
        val source = UrlBasedCorsConfigurationSource()
        source.registerCorsConfiguration("/**", configuration)
        return source
    }
}