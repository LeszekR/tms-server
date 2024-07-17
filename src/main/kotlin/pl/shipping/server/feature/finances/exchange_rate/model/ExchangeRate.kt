package pl.shipping.server.feature.finances.exchange_rate.model

import jakarta.persistence.*
import pl.shipping.server.feature.company.model.Currency
import java.time.LocalDate

@Entity
data class ExchangeRate(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    val id: Int? = null,

    @Enumerated(EnumType.STRING)
    val currency: Currency,

    val effectiveDate: LocalDate,

    val tradingDate: LocalDate,

    val mid: Double,

    val midCode: String,

    val bid: Double?,

    val bidCode: String?,
) {
    class Builder {
        private var id: Int? = null
        private lateinit var currency: Currency
        private lateinit var effectiveDate: LocalDate
        private lateinit var tradingDate: LocalDate
        private var mid: Double = 0.0
        private lateinit var midCode: String
        private var bid: Double? = null
        private var bidCode: String? = null

        fun id(id: Int?) = apply { this.id = id }
        fun currency(currency: Currency) = apply { this.currency = currency }
        fun effectiveDate(effectiveDate: LocalDate) = apply { this.effectiveDate = effectiveDate }
        fun tradingDate(tradingDate: LocalDate) = apply { this.tradingDate = tradingDate }
        fun mid(mid: Double) = apply { this.mid = mid }
        fun midCode(midCode: String) = apply { this.midCode = midCode }
        fun bid(bid: Double?) = apply { this.bid = bid }
        fun bidCode(bidCode: String?) = apply { this.bidCode = bidCode }

        fun build() = ExchangeRate(id, currency, effectiveDate, tradingDate, mid, midCode, bid, bidCode)
    }
}