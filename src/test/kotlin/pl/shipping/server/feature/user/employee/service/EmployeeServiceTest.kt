package pl.shipping.server.feature.user.employee.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.RolesDefinition

class EmployeeServiceTest : IntegrationTest() {

    @Autowired
    private lateinit var employeeService: EmployeeService

    @Test
    fun `should get list of all employees`() {
        //given
        val numberOfEmployeesInDb = RolesDefinition.values().size + 1 // each for role plus one deactivated

        //when
        val result = employeeService.findAll()

        //then
        assertThat(result).hasSize(numberOfEmployeesInDb)
    }
}