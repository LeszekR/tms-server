package pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto

import com.fasterxml.jackson.annotation.JsonProperty
import java.time.LocalDate

data class NbpTableResultDto(
    @JsonProperty("no")
    val tableNumber: String,
    val tradingDate: LocalDate? = null,
    val effectiveDate: LocalDate,
    val rates: List<NbpRateDto>,
    val table: NbpTable
)