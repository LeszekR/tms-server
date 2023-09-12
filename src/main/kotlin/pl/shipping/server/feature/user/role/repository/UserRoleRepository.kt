package pl.shipping.server.feature.user.role.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.role.model.UserRole

interface UserRoleRepository: JpaRepository<UserRole, Long> {

    fun findByName(name: String): UserRole?
}