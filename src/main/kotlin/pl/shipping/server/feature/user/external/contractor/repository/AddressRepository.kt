package pl.shipping.server.feature.user.external.contractor.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.external.contractor.model.Address

interface AddressRepository: JpaRepository<Address, Int> {
}