package pl.shipping.server.config.api

import io.swagger.v3.oas.models.Components
import io.swagger.v3.oas.models.OpenAPI
import io.swagger.v3.oas.models.info.Info
import io.swagger.v3.oas.models.security.SecurityRequirement
import io.swagger.v3.oas.models.security.SecurityScheme
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

@Configuration
class SwaggerConfiguration {

    companion object {
        const val BEARER_AUTH = "bearerAuth"
    }
    @Bean
    fun customizeOpenAPI(): OpenAPI {
        return OpenAPI()
            .info(prepareInfo())
            .addSecurityItem(prepareSecurityConfiguration())
            .components(prepareComponent())
    }

    private fun prepareInfo(): Info {
        return Info()
            .title("Shipping Server API")
            .description(
                "In order to use the api first use 'authentication-controller/login' endpoint to obtain the JWT token. " +
                        "In the next step find 'Authorize' button below this text and paste the received JWT token"
            )
    }

    private fun prepareComponent(): Components {
        return Components().addSecuritySchemes(BEARER_AUTH, prepareSecurityScheme())
    }

    private fun prepareSecurityScheme(): SecurityScheme {
        return SecurityScheme()
            .name(BEARER_AUTH)
            .type(SecurityScheme.Type.HTTP)
            .scheme("Bearer")
            .bearerFormat("JWT")
    }

    private fun prepareSecurityConfiguration(): SecurityRequirement {
        return SecurityRequirement().addList(BEARER_AUTH)
    }
}