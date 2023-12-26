package pl.shipping.server.feature.user.role.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.role.model.UserRole
import pl.shipping.server.feature.user.role.repository.UserRoleRepository

@Service
class UserRoleService(private val rolesRepository: UserRoleRepository) {

    fun getAll(): List<UserRole> {
       return rolesRepository.findAll();
    }
}