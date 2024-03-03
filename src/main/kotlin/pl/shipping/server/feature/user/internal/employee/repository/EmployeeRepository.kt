package pl.shipping.server.feature.user.internal.employee.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission

interface EmployeeRepository : JpaRepository<Employee, Int> {
    fun findByLogin(login: String): Employee?
    fun countByLogin(login: String): Long
    fun findByUserPermission_Role(role: UserRole): List<Employee>
    fun countByUserPermission_RoleAndDeactivated(role: UserRole, deactivated: Boolean): Int
    fun findFirstByUserPermissionAndDeactivated(role: UserPermission, deactivated: Boolean): Employee?
    fun findFirstByDeactivated(deactivated: Boolean): Employee?
    fun findByDeactivated(deactivated: Boolean): List<Employee>
    fun findByDeactivatedOrderByLogin(deactivated: Boolean): List<Employee>
}