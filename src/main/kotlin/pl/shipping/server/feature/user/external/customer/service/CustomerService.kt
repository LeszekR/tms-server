package pl.shipping.server.feature.user.external.customer.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.external.customer.model.Customer
import pl.shipping.server.feature.user.external.customer.repository.CustomerRepository

@Service
class CustomerService(private val customerRepository: CustomerRepository) {
    fun getList(): List<Customer> {
       return customerRepository.findAll()
    }
}