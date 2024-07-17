package pl.shipping.server.feature.finances.exchange_rate.api

import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.model.SupportedCountry
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import java.time.LocalDate

interface ExchangeRateApi {
    fun getRates(rangeStart: LocalDate, rangeEnd: LocalDate, scopedCurrencies: List<Currency>): List<ExchangeRate>

    fun getOriginCountry(): SupportedCountry
}