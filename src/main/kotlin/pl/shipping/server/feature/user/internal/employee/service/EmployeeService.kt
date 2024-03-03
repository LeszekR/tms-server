package pl.shipping.server.feature.user.internal.employee.service

import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.messaging.service.MailService
import pl.shipping.server.feature.user.internal.employee.exception.EmployeeException
import pl.shipping.server.feature.user.internal.employee.exception.PermissionException
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository

@Service
class EmployeeService(
    private val employeeRepository: EmployeeRepository,
    private val permissionRepository: UserPermissionRepository,
    private val mailService: MailService
) {

    fun getActiveEmployees(): List<Employee> {
        return employeeRepository.findByDeactivatedOrderByLogin(false)
    }

    fun disable(id: Int) {
        val employee = employeeRepository.findByIdOrNull(id) ?: throw EmployeeException("Użytkownik o takim id nie istnieje")
        if (employee.userPermission.role == UserRole.szef) {
            validateIfIsLastRemainingBoss()
        }
        employeeRepository.save(employee.copy(deactivated = true))
    }

    private fun validateIfIsLastRemainingBoss() {
        if (employeeRepository.countByUserPermission_RoleAndDeactivated(UserRole.szef, false) < 2) {
            throw EmployeeException("Nie można deaktywować ostatniego aktywnego użytkownika z rolą ${UserRole.szef}")
        }
    }

    fun save(employee: Employee): Employee {
        val isNewToRegister = employee.id == null

        if (isNewToRegister) {
            validateLoginIsUnique(employee)
            val title = "Witaj ${employee.firstName} ${employee.lastName}"
            val content = "Zostałeś zarejetrowany w programie. Twoje tymczasowe hasło to: ${employee.password}"
            mailService.sendMail(employee.email, title, content)
        }

        return employeeRepository.save(employee.copy(password = TokenService.hashPassword(employee.password)))
    }

    private fun validateLoginIsUnique(employee: Employee) {
        if (employeeRepository.countByLogin(employee.login) > 0) {
            throw EmployeeException("Login ${employee.login} już istnieje w bazie danych")
        }
    }

    fun getAllPermissions(): List<UserPermission> {
        return permissionRepository.findAll()
    }

    fun updatePermission(toUpdate: UserPermission): UserPermission {
        permissionRepository.findByRoleAndId(toUpdate.role, toUpdate.id!!)
            ?: throw PermissionException("Nie znaleziono uprawnienia o takim ID")

        return permissionRepository.save(toUpdate)
    }
}