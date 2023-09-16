package pl.shipping.server.feature.money.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.money.model.Currency

interface CurrencyRepository: JpaRepository<Currency, String>