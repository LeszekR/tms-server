package pl.shipping.server.feature.finances.exchange_rate.api

import org.springframework.stereotype.Component
import pl.shipping.server.feature.company.model.SupportedCountry

@Component
class ExchangeRateApiFactory(private val exchangeRateApis: List<ExchangeRateApi>) {

    private val exchangeRateApiMap: Map<SupportedCountry, ExchangeRateApi> =
        exchangeRateApis.associateBy { it.getOriginCountry() }

    fun getExchangeRateApi(country: SupportedCountry): ExchangeRateApi {
        return exchangeRateApiMap[country]!!
    }
}