package pl.shipping.server.feature.user.role.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.RolesDefinition

internal class UserRoleServiceTest : IntegrationTest() {

    @Autowired
    private lateinit var service: UserRoleService


    @Test
    fun `should find every defined role in database`() {
        //given, when
        val result = service.getAll()

        //then
        assertThat(result).hasSize(RolesDefinition.values().size)
    }
}