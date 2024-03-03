package pl.shipping.server.config.security.controller

import org.assertj.core.api.Assertions
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import org.junit.jupiter.params.provider.ValueSource
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.dto.LoginDto
import pl.shipping.server.config.security.dto.NewPasswordDto
import pl.shipping.server.config.security.dto.ResetPasswordRequestDto
import pl.shipping.server.config.security.model.ROLE_OWNER
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository
import pl.shipping.server.utils.DatabaseFixture

internal class SecurityTest : IntegrationTest() {

    @Autowired
    lateinit var userPermissionRepository: UserPermissionRepository

    @ParameterizedTest
    @EnumSource(UserRole::class)
    fun `should login when password is correct`(userRole: UserRole) {
        //given
        val role = userPermissionRepository.findByRole(userRole)!!
        val emp = employeeRepository.findFirstByUserPermissionAndDeactivated(role, false)!!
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
            .andExpect(status().isUnauthorized)
            .andExpect(jsonPath("$.token").doesNotExist())
    }

    @ParameterizedTest
    @EnumSource(UserRole::class)
    fun `should fail to login if password is incorrect`(userRole: UserRole) {
        //given
        val role = userPermissionRepository.findByRole(userRole)!!
        val emp = employeeRepository.findFirstByUserPermissionAndDeactivated(role, false)!!
        val payload = LoginDto(emp.login, "wrong password!!!")

        //when, then
        apiHelper.postRequest("/auth/login", payload)
            .andExpect(status().isUnauthorized)
            .andExpect(jsonPath("$.token").doesNotExist())
    }

    @Test
    fun `should forbid unauthenticated user to get data`() {
        //given, when, then
        apiHelper.getRequest("/shipment/order", employee = null)
            .andExpect(status().isUnauthorized)
    }

    @Disabled("Need to introduce dto for registration and dto for read")
    @ParameterizedTest
    @EnumSource(UserRole::class)
    fun `only company owner is able to add new employee`(userRole: UserRole) {
        //given
        val expectedHttpStatus = if (userRole == UserRole.szef) 200 else 403
        val role = userPermissionRepository.findAll().get(0)

        val employeeToSave = Employee(firstName = "imie", lastName = "nazwisko", login = "login", password = DatabaseFixture.password, email = "email", userPermission = role)

        //when, then
        apiHelper.postRequest(path = "/employee", content = employeeToSave, requestorRole = userRole)
            .andExpect(status().`is`(expectedHttpStatus))
    }

    @ParameterizedTest
    @EnumSource(value = UserRole::class, mode = EnumSource.Mode.EXCLUDE, names = [ROLE_OWNER])
    fun `non-owner role is forbidden to view employees`(userRole: UserRole) {
        //given
        val employee = employeeRepository.findByUserPermission_Role(userRole).first()
        // when, then
        apiHelper.getRequest("/employees", employee)
            .andExpect(status().isForbidden)
    }

    @Test
    fun `owner is able to view employees`() {
        //given
        val employee = employeeRepository.findByUserPermission_Role(UserRole.szef).first()
        // when, then
        apiHelper.getRequest("/employees", employee)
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
    fun `should change password if user data is correct`() {
        //given
        val user = employeeRepository.findAll().first { !it.deactivated }!!
        val initialPasswordHash = user.password

        val requestBody = NewPasswordDto(oldPassword = "witaj", newPassword = "witaj123")

        // when
        apiHelper.putRequest(path = "/auth/password/change", requestBody, user)
            .andExpect(status().isOk)

        // then
        val afterUpdate = employeeRepository.findByIdOrNull(user.id)!!
        Assertions.assertThat(initialPasswordHash).isNotEqualTo(afterUpdate)

        employeeRepository.save(afterUpdate.copy(password = DatabaseFixture.passwordHashed))
    }

    @ParameterizedTest
    @ValueSource(strings = ["2short", "12345678", "longButNoDigits"])
    fun `should not allow to change password if does not meet rewuirements`(badNewPassword: String) {
        //given
        val user = employeeRepository.findAll().first { !it.deactivated }!!
        val initialPasswordHash = user.password

        val requestBody = NewPasswordDto(oldPassword = "witaj", newPassword = badNewPassword)

        // when
        apiHelper.putRequest(path = "/auth/password/change", requestBody, user)
            .andExpect(status().isBadRequest)

        // then
        val afterUpdate = employeeRepository.findByIdOrNull(user.id)!!.password
        Assertions.assertThat(initialPasswordHash).isEqualTo(afterUpdate)
    }
}