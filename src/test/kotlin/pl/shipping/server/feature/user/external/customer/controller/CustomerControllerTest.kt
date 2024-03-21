package pl.shipping.server.feature.user.external.customer.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.hasSize
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.user.external.customer.repository.CustomerRepository

class CustomerControllerTest : IntegrationTest() {

    @Autowired
    lateinit var customerRepository: CustomerRepository

    @Test
    fun `should get list of all available customers`() {
        //given
        val employees = employeeRepository.findAll()
        databaseFixture.insertCustomer()
        val customerCount = customerRepository.count().toInt()
        assertThat(customerCount).isGreaterThan(0)

        //when, then
        apiHelper.getRequest("/customers", employees.first())
            .andExpect(jsonPath("$", hasSize<Int>(customerCount)))
    }
}