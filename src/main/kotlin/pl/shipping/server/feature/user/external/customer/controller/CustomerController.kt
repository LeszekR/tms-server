package pl.shipping.server.feature.user.external.customer.controller

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.user.external.customer.model.Customer
import pl.shipping.server.feature.user.external.customer.service.CustomerService

@RestController
@RequestMapping("customers")
class CustomerController(private val customerService: CustomerService) {

    @GetMapping
    fun getList(): List<Customer> {
        return customerService.getList()
    }
}