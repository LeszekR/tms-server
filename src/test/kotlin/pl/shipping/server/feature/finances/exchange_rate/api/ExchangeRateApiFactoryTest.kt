package pl.shipping.server.feature.finances.exchange_rate.api

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.company.model.SupportedCountry

class ExchangeRateApiFactoryTest : IntegrationTest() {

    @Autowired
    lateinit var exchangeRateApiFactory: ExchangeRateApiFactory

    @ParameterizedTest
    @EnumSource(SupportedCountry::class)
    fun `should have all bank apis per supported country`(supportedCountry: SupportedCountry) {
        //given, when, then
        assertThat(exchangeRateApiFactory.getExchangeRateApi(supportedCountry)).isNotNull()
    }
}