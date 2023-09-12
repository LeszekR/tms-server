package pl.shipping.server.config.security.controller

import org.junit.jupiter.api.Assertions.*
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.*
import pl.shipping.server.Fixture
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.dto.LoginDto
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.repository.UserRoleRepository

internal class SecurityTest : IntegrationTest() {

    @Autowired
    lateinit var employeeRepository: EmployeeRepository

    @Autowired
    lateinit var userRoleRepository: UserRoleRepository

    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `should login when password is correct`(rolesDefinition: RolesDefinition) {
        //given
        val role = userRoleRepository.findByName(rolesDefinition.value)!!
        val emp = employeeRepository.findFirstByUserRoleAndDeactivated(role, false)!!
        val payload = LoginDto(emp.login, Fixture.password)

        //when, then
        apiHelper.postRequest("/auth/login", payload)
            .andExpect(status().isOk)
            .andExpect(jsonPath("$.token").exists())
    }

    @Test
    fun `should not login when user is deactivated`() {
        //given
        val emp = employeeRepository.findFirstByDeactivated(true)!!
        val payload = LoginDto(emp.login, Fixture.password)

        //when, then
        apiHelper.postRequest("/auth/login", payload)
            .andExpect(status().isForbidden)
            .andExpect(jsonPath("$.token").doesNotExist())
    }

    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `should fail to login if password is incorrect`(rolesDefinition: RolesDefinition) {
        //given
        val role = userRoleRepository.findByName(rolesDefinition.value)!!
        val emp = employeeRepository.findFirstByUserRoleAndDeactivated(role, false)!!
        val payload = LoginDto(emp.login, "wrong password!!!")

        //when, then
        apiHelper.postRequest("/auth/login", payload)
            .andExpect(status().isForbidden)
            .andExpect(jsonPath("$.token").doesNotExist())
    }

    @Test
    fun `should forbid unauthenticated user to get data`() {
        //given, when, then
        apiHelper.getRequest("/shipment/order")
            .andExpect(status().isUnauthorized)
    }

    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `only company owner is able to add new employee`(rolesDefinition: RolesDefinition) {
        //given
        val role = userRoleRepository.findByName(rolesDefinition.value)!!
        val emp = employeeRepository.findFirstByUserRoleAndDeactivated(role, false)!!

        //when, then
        val expectedHttpStatus = if (rolesDefinition == RolesDefinition.Owner) 200 else 403

        apiHelper.postRequest(path = "/employee", employeeThatMakesRequest = emp)
            .andExpect(status().`is`(expectedHttpStatus))
    }

    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `every logged user is able to view employees`(rolesDefinition: RolesDefinition) {
        //given
        val role = userRoleRepository.findByName(rolesDefinition.value)!!
        val emp = employeeRepository.findFirstByUserRoleAndDeactivated(role, false)!!

        //when, then
        apiHelper.getRequest(path = "/employee", employeeThatMakesRequest = emp)
            .andExpect(status().isOk)
    }
}