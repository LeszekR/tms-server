package pl.shipping.server.feature.user.external.customer.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.external.customer.model.Customer

interface CustomerRepository: JpaRepository<Customer, Int> {
}
