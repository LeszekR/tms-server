package pl.shipping.server.feature.finances.exchange_rate.dto

import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import java.time.LocalDate

data class ExchangeRateSaveDto(
    val effectiveDate: LocalDate,
    val tradingDate: LocalDate,
    val midCode: String,
    val bidCode: String?,
    val rates: Map<Currency, MidAndBidDto>
) {

    fun toExchangeRates(): List<ExchangeRate> {
        val base = ExchangeRate.Builder()
            .tradingDate(tradingDate)
            .effectiveDate(effectiveDate)
            .midCode(midCode)
            .bidCode(bidCode)
        return rates.map {
            base
                .currency(it.key)
                .mid(it.value.mid)
                .bid(it.value.bid)
                .build()
        }
    }
}

data class MidAndBidDto(
    val mid: Double,
    val bid: Double?,
)