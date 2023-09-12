package pl.shipping.server.feature.user.employee.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.role.model.UserRole

interface EmployeeRepository : JpaRepository<Employee, Long> {
    fun findByLogin(login: String): Employee?
    fun findByUserRole(role: UserRole): List<Employee>
    fun findByUserRoleAndDeactivated(role: UserRole, deactivated: Boolean): List<Employee>
    fun findFirstByUserRoleAndDeactivated(role: UserRole, deactivated: Boolean): Employee?
    fun findFirstByDeactivated(deactivated: Boolean): Employee?
}