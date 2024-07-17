package pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto

import com.fasterxml.jackson.annotation.JsonProperty

class NbpRateDto(
    @JsonProperty("code")
    val currency: String,
    val mid: Double? = null,
    val bid: Double? = null,
)