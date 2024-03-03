package pl.shipping.server.feature.user.internal.employee.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.user.internal.employee.model.UserPermission

interface UserPermissionRepository : JpaRepository<UserPermission, Short> {

    fun findByRole(role: UserRole): UserPermission?
    fun findByRoleAndId(role: UserRole, id: Short): UserPermission?
}