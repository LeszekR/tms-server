package pl.shipping.server.feature.dictionary.client.controller

import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.dictionary.client.repository.ClientShipmentTextRepository
import pl.shipping.server.feature.user.external.client.repository.ClientRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class ClientShipmentTextControllerTest : IntegrationTest() {

    @Autowired
    lateinit var repository: ClientShipmentTextRepository
    @Autowired
    lateinit var clientRepository: ClientRepository

    lateinit var boss: Employee

    @BeforeEach
    fun prepare() {
        boss = databaseFixture.getEmployees().first { it.userPermission.role == UserRole.szef }
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should get list`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should save`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should update`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should delete`() {
    }

    private fun prepareClientText() {
        val client = clientRepository.findAll().first()
    }
}