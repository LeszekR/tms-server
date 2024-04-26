package pl.shipping.server.feature.finances.exchange_rate.dto.api

import com.fasterxml.jackson.annotation.JsonProperty
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpCurrency
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpTable
import java.time.LocalDate

class NbpTableResultDto(
    @JsonProperty("no")
    val tableNumber: String,
    val tradingDate: LocalDate? = null,
    val effectiveDate: LocalDate,
    val rates: List<NbpRateDto>,
    val table: NbpTable
) {
    fun getRequiredRates(): Map<NbpCurrency, NbpRateDto> {
        return rates
            .filter { NbpCurrency.handledCurrencies.contains(it.currency) }
            .associateBy { NbpCurrency.valueOf(it.currency) }
    }
}