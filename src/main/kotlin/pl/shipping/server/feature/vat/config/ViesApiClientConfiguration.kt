package pl.shipping.server.feature.vat.config

import eu.viesapi.client.VIESAPIClient
import org.springframework.beans.factory.annotation.Value
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import java.net.URI

@Configuration
class ViesApiClientConfiguration {
    @Bean
    fun viesApiClient(
            @Value("\${api.vies.url}") url: String,
            @Value("\${api.vies.key}") key: String,
            @Value("\${api.vies.id}") id: String
    ): VIESAPIClient {
        return VIESAPIClient(id, key).apply {
            setURL(URI.create(url).toURL())
        }
    }
}
