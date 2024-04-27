package pl.shipping.server.feature.finances.exchange_rate.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import java.time.LocalDate

interface ExchangeRateRepository: JpaRepository<ExchangeRate, LocalDate> {

    fun findTopByOrderByEffectiveDateDesc(): ExchangeRate?
    fun findTopBycNumberIsNullOrderByEffectiveDate(): ExchangeRate?
    fun findByTradingDateAfterOrderByTradingDateDesc(from: LocalDate): List<ExchangeRate>
}