package pl.shipping.server.config.security.controller

import org.assertj.core.api.Assertions
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.dto.LoginDto
import pl.shipping.server.config.security.dto.NewPasswordDto
import pl.shipping.server.config.security.dto.ResetPasswordRequestDto
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.repository.UserRoleRepository
import pl.shipping.server.utils.DatabaseFixture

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
        val payload = LoginDto(emp.login, DatabaseFixture.password)

        //when, then
        apiHelper.postRequest("/auth/login", payload)
            .andExpect(status().isOk)
            .andExpect(jsonPath("$.token").exists())
    }

    @Test
    fun `should not login when user is deactivated`() {
        //given
        val emp = employeeRepository.findFirstByDeactivated(true)!!
        val payload = LoginDto(emp.login, DatabaseFixture.password)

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
        apiHelper.getRequest("/shipment/order", requestorRole = null)
            .andExpect(status().isUnauthorized)
    }

    @Disabled("Need to introduce dto for registration and dto for read")
    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `only company owner is able to add new employee`(rolesDefinition: RolesDefinition) {
        //given
        val expectedHttpStatus = if (rolesDefinition == RolesDefinition.Owner) 200 else 403
        val role = userRoleRepository.findAll().get(0)

        val employeeToSave = Employee(firstName = "imie", lastName = "nazwisko", login = "login", password = DatabaseFixture.password, email = "email", userRole = role)

        //when, then
        apiHelper.postRequest(path = "/employee", content = employeeToSave, requestorRole = rolesDefinition)
            .andExpect(status().`is`(expectedHttpStatus))
    }

    @ParameterizedTest
    @EnumSource(RolesDefinition::class)
    fun `every logged user is able to view employees`(rolesDefinition: RolesDefinition) {
        //given, when, then
        apiHelper.getRequest(path = "/employee", requestorRole = rolesDefinition)
            .andExpect(status().isOk)
    }

    @Test
    fun `should reset password if data is correct`() {
        //given
        val user = employeeRepository.findAll().first { !it.deactivated }!!
        val initialPasswordHash = user.password

        val requestBody = ResetPasswordRequestDto(user.login)

        // when
        apiHelper.postRequest(path = "/auth/password/reset", requestBody, user)
            .andExpect(status().isOk)

        // then
        val afterUpdate = employeeRepository.findByIdOrNull(user.id)!!
        Assertions.assertThat(initialPasswordHash).isNotEqualTo(afterUpdate)

        employeeRepository.save(afterUpdate.copy(password = DatabaseFixture.passwordHashed))
    }

    @Test
    fun `should not reset password if data is correct and should not user know about it`() {
        //given
        val user = employeeRepository.findAll().first { !it.deactivated }!!
        val initialPasswordHash = user.password

        val requestBody = ResetPasswordRequestDto(user.login)

        // when
        apiHelper.postRequest(path = "/auth/password/reset", requestBody, user)
            .andExpect(status().isOk)

        // then
        val afterUpdate = employeeRepository.findByIdOrNull(user.id)!!
        Assertions.assertThat(initialPasswordHash).isNotEqualTo(afterUpdate)

        employeeRepository.save(afterUpdate.copy(password = DatabaseFixture.passwordHashed))
    }

    @Test
    fun `should change password if data is correct`() {
        //given
        val user = employeeRepository.findAll().first { !it.deactivated }!!
        val initialPasswordHash = user.password

        val requestBody = NewPasswordDto(oldPassword = "witaj", newPassword = "test")

        // when
        apiHelper.putRequest(path = "/auth/password/change", requestBody, user)
            .andExpect(status().isOk)

        // then
        val afterUpdate = employeeRepository.findByIdOrNull(user.id)!!
        Assertions.assertThat(initialPasswordHash).isNotEqualTo(afterUpdate)

        employeeRepository.save(afterUpdate.copy(password = DatabaseFixture.passwordHashed))
    }
}