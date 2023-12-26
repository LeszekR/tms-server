package pl.shipping.server.config

import jakarta.annotation.PostConstruct
import org.springframework.context.annotation.Profile
import org.springframework.stereotype.Component
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.model.UserRole
import pl.shipping.server.feature.user.role.repository.UserRoleRepository

@Component
@Profile("dev")
class DatabaseFixture(
    private val employeeRepository: EmployeeRepository,
    private val rolesRepository: UserRoleRepository,
) {

    companion object {
        const val password = "witaj"
        private val passwordHashed = TokenService.hashPassword(password)
    }

    @PostConstruct
    private fun insertStaticData() {
        if(rolesRepository.count() > 0) {
            return
        }
        val bossRole = RolesDefinition.values()
            .map { UserRole(name = it.value) }
            .map { rolesRepository.save(it) }
            .first { role -> role.name.equals("szef") }


        val emp = Employee(
            firstName = "admin",
            lastName = "admin",
            login = "admin",
            password = passwordHashed,
            userRole = bossRole,
            email = "admin@admin"
        )

        employeeRepository.save(emp)
    }
}