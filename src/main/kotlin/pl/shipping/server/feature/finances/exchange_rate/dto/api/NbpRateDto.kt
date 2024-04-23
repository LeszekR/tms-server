package pl.shipping.server.feature.finances.exchange_rate.dto.api

import com.fasterxml.jackson.annotation.JsonProperty

class NbpRateDto(
    @JsonProperty("code")
    val currency: String,
    val mid: Double? = null,
    val bid: Double? = null,
)