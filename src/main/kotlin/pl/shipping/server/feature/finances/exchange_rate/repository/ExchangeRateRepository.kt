package pl.shipping.server.feature.finances.exchange_rate.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import java.time.LocalDate

interface ExchangeRateRepository : JpaRepository<ExchangeRate, Int> {

    fun findTopByOrderByEffectiveDateDesc(): ExchangeRate?
    fun countByTradingDateOrEffectiveDate(tradingTade: LocalDate, effectiveDate: LocalDate): Int
    fun findByBidCodeIsNullOrderByEffectiveDate(): List<ExchangeRate>
    fun findByTradingDateAfterOrderByTradingDateDesc(from: LocalDate): List<ExchangeRate>
    fun findAllByTradingDateIn(tradingDates: List<LocalDate>): List<ExchangeRate>
}