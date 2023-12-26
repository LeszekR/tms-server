package pl.shipping.server.feature.user.internal.employee.controller

import org.junit.jupiter.api.Test
import pl.shipping.server.IntegrationTest

internal class EmployeeControllerTest : IntegrationTest() {

    @Test
    fun `should get list of all employees`() {
        //given
        apiHelper.getRequest("/employees")

    }

    @Test
    fun save() {
    }

    @Test
    fun disable() {
    }
}