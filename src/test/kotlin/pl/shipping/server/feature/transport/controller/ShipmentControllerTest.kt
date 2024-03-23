package pl.shipping.server.feature.transport.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.hasSize
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.transport.repository.ShipmentOrderRepository
import pl.shipping.server.feature.transport.repository.ShipmentTransportRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class ShipmentControllerTest : IntegrationTest() {

    @Autowired
    lateinit var shipmentOrderRepository: ShipmentOrderRepository

    @Autowired
    lateinit var shipmentTransportRepository: ShipmentTransportRepository

    lateinit var caller: Employee

    @BeforeEach
    fun prepareData() {
        caller = employeeRepository.findByUserPermission_Role(UserRole.spedytor).first()
        databaseFixture.insertOrderData()
    }

    @Test
    @Disabled("let's get back to this when doing shipment feature")
    fun `should get orders`() {
        //given
        val expectedCount = shipmentOrderRepository.count().toInt()
        assertThat(expectedCount).isGreaterThan(0)

        //when, then
        apiHelper.getRequest("/shipment/orders", caller)
            .andExpect(jsonPath("$", hasSize<Int>(expectedCount)))
    }

    @Test
    @Disabled("let's get back to this when doing shipment feature")
    fun `should get transports`() {
        //given
        val expectedCount = shipmentTransportRepository.count().toInt()
        assertThat(expectedCount).isGreaterThan(0)

        //when, then
        apiHelper.getRequest("/shipment/transports", caller)
            .andExpect(jsonPath("$", hasSize<Int>(expectedCount)))
    }
}