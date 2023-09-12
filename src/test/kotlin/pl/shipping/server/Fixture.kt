package pl.shipping.server

import jakarta.annotation.PostConstruct
import net.datafaker.Faker
import org.springframework.stereotype.Component
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.model.UserRole
import pl.shipping.server.feature.user.role.repository.UserRoleRepository

@Component
class Fixture(
    private val employeeRepository: EmployeeRepository,
    private val rolesRepository: UserRoleRepository,
) {

    companion object {
        const val password = "witaj"
        private val passwordHashed = TokenService.hashPassword(password)
        private val faker = Faker()
    }

    @PostConstruct
    fun prepareStaticData() {
        insertRoles()
        insertUserForEachRole()
        insertDeletedUser()
    }

    fun deleteData() {
    }

    private fun insertRoles() {
        RolesDefinition.values()
            .map { UserRole(name = it.value) }
            .forEach { rolesRepository.save(it) }
    }

    private fun insertUserForEachRole() {
        rolesRepository.findAll().forEach { prepareEmployee(it.name) }
    }

    fun prepareEmployee(role: RolesDefinition): Employee {
        return prepareEmployee(role.name)
    }

    fun prepareEmployee(roleName: String): Employee {
        val userRole = rolesRepository.findByName(roleName)!!
        val emp = Employee(
            firstName = faker.name().firstName(),
            lastName = faker.name().lastName(),
            login = faker.name().username(),
            password = passwordHashed,
            userRole = userRole
        )

        return employeeRepository.save(emp)
    }

    private fun insertDeletedUser(): Employee {
        val userRole = rolesRepository.findByName(RolesDefinition.Employee.value)!!
        val emp = Employee(
            firstName = faker.name().firstName(),
            lastName = faker.name().lastName(),
            login = faker.name().username(),
            password = passwordHashed,
            userRole = userRole,
            deactivated = true
        )
        return employeeRepository.save(emp)
    }
}