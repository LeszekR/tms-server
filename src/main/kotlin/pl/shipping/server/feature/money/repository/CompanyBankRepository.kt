package pl.shipping.server.feature.money.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.money.model.CompanyBank

interface CompanyBankRepository: JpaRepository<CompanyBank, Short>