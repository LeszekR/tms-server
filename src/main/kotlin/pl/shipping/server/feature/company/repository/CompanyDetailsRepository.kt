package pl.shipping.server.feature.company.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.company.model.CompanyDetails

interface CompanyDetailsRepository : JpaRepository<CompanyDetails, Int> {
}