package pl.shipping.server.feature.user.external.contractor.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.external.contractor.model.Contractor

interface ContractorRepository: JpaRepository<Contractor, Int> {

    fun findByDeleted(deleted: Boolean): List<Contractor>
}