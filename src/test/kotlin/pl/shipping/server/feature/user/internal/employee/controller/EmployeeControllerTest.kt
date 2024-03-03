package pl.shipping.server.feature.user.internal.employee.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers.hasSize
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository

internal class EmployeeControllerTest : IntegrationTest() {

    @Autowired
    lateinit var permissionRepository: UserPermissionRepository

    lateinit var boss: Employee

    @BeforeEach
    fun setup() {
        boss = employeeRepository.findByUserPermission_Role(UserRole.szef).first()
    }

    @Test
    fun `should get list of all active employees`() {
        //given
        val expectedNumberOfEmployees = employeeRepository.findByDeactivated(false).size

        //when, then
        apiHelper.getRequest("/employees", employee = boss)
            .andExpect(jsonPath("$", hasSize<Int>(expectedNumberOfEmployees)))
    }

    @Test
    fun `should save new user`() {
        //given
        val initialNumberOfEmployees = employeeRepository.count()

        val userPermissions = permissionRepository.findByRole(UserRole.spedytor)!!
        val toSave = Employee(
            firstName = "imie",
            lastName = "nazwisko",
            login = "someLogin",
            email = "some.email",
            userPermission = userPermissions
        )

        //when
        apiHelper.postRequest("/employees", toSave, boss)
            .andExpect(status().isOk)
            .andExpect(jsonPath("\$.id").exists())

        //then
        assertThat(employeeRepository.count()).isEqualTo(initialNumberOfEmployees + 1)
    }

    @Test
    fun `should disable user`() {
        //given
        val toBeDisabled = databaseFixture.prepareEmployee(UserRole.spedytor)
        val initialActiveEmployeesSize = employeeRepository.findByDeactivated(false).size

        //when
        apiHelper.deleteRequest("/employees/${toBeDisabled.id}", employee = boss)
            .andExpect { status().isOk }

        //the
        val activeEmployeesSize = employeeRepository.findByDeactivated(false).size
        assertThat(activeEmployeesSize).isEqualTo(initialActiveEmployeesSize - 1)
    }


    @Test
    fun `should not disable last remaining boss`() {
        //given
        val initialNumberOfBosses = employeeRepository.findByUserPermission_Role(UserRole.szef).size
        assertThat(initialNumberOfBosses).isEqualTo(1)

        //when
        apiHelper.deleteRequest("/employees/${boss.id}", employee = boss)
            .andExpect { status().is4xxClientError }

        //then
        val numberOfBosses = employeeRepository.findByUserPermission_Role(UserRole.szef).size
        assertThat(numberOfBosses).isEqualTo(numberOfBosses)
    }

    @Test
    fun `should get list of all permissions available`() {
        //given, when, then
        apiHelper.getRequest("/employees/permissions", employee = boss)
            .andExpect(jsonPath("$", hasSize<Int>(UserRole.values().size)))
    }

    @Test
    fun `should update permission`() {
        //given
        val initialStatus = permissionRepository.findByRole(UserRole.asystent)!!
        val toUpdateWithOppositeWhiteListStatus = initialStatus.copy(whitelisted = !initialStatus.whitelisted)

        // when
        apiHelper.postRequest("/employees/permissions", toUpdateWithOppositeWhiteListStatus, boss)
            .andExpect { status().isOk }

        //then
        val afterUpdate = permissionRepository.findByIdOrNull(initialStatus.id)!!
        assertThat(afterUpdate.whitelisted).isEqualTo(!initialStatus.whitelisted)
    }

    @Test
    fun `should not allow to create new permission`() {
        //given
        val initialCount = permissionRepository.count()
        val toInsert = UserPermission(role = UserRole.spedytor)

        // when
        apiHelper.postRequest("/employees/permissions", toInsert, boss)
            .andExpect { status().is4xxClientError }

        //then
        assertThat(permissionRepository.count()).isEqualTo(initialCount)
    }
}