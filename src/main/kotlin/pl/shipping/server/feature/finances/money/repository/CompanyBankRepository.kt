package pl.shipping.server.feature.finances.money.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.finances.money.model.CompanyBank

interface CompanyBankRepository: JpaRepository<CompanyBank, Short>