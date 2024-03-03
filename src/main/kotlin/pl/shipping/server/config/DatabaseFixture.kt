package pl.shipping.server.config

import jakarta.annotation.PostConstruct
import org.springframework.context.annotation.DependsOn
import org.springframework.context.annotation.Profile
import org.springframework.stereotype.Component
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository

@DependsOn("authenticationService") //make sure roles are inserted
@Component
@Profile("dev")
class DatabaseFixture(
    private val employeeRepository: EmployeeRepository,
    private val rolesRepository: UserPermissionRepository,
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
        val bossRole = UserRole.values()
            .map { UserPermission(role = it) }
            .map { rolesRepository.save(it) }
            .first { role -> role.equals(UserRole.szef) }


        val emp = Employee(
            firstName = "admin",
            lastName = "admin",
            login = "admin",
            password = passwordHashed,
            userPermission = bossRole,
            email = "admin@admin"
        )

        employeeRepository.save(emp)
    }
}