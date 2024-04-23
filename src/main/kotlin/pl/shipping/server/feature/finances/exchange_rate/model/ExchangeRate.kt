package pl.shipping.server.feature.finances.exchange_rate.model

import com.fasterxml.jackson.annotation.JsonProperty
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import java.math.BigDecimal
import java.time.LocalDate

@Entity
data class ExchangeRate(

    @Id
    @Column(name = "date_trading")
    val tradingDate: LocalDate,

    @Column(name = "date_effective")
    val effectiveDate: LocalDate = tradingDate.plusDays(1),

    @Column(name = "nbp_table_c_number")
    @get:JsonProperty("cNumber")
    val cNumber: String? = null,

    @Column(name = "nbp_table_a_number")
    @get:JsonProperty("aNumber")
    val aNumber: String,

    @get:JsonProperty("aEurPln")
    val aEurPln: BigDecimal,

    @get:JsonProperty("aGbpPln")
    val aGbpPln: BigDecimal,

    @get:JsonProperty("aSekPln")
    val aSekPln: BigDecimal,

    @get:JsonProperty("cEurPln")
    val cEurPln: BigDecimal? = null,

    @get:JsonProperty("cGbpPln")
    val cGbpPln: BigDecimal? = null,

    @get:JsonProperty("cSekPln")
    val cSekPln: BigDecimal? = null,
)