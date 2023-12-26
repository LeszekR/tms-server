package pl.shipping.server.feature.user.external.contractor.controller

import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.user.external.contractor.repository.ContractorRepository

internal class ContractorControllerTest : IntegrationTest() {

    @Autowired
    lateinit var contractorRepository: ContractorRepository

    @Test
    fun `should get only active contractors`() {
    }

    @Test
    fun `should get all contractors`() {
    }

    @Test
    fun `should save new`() {
    }

    @Test
    fun `should update existing`() {
    }

    @Test
    fun `should deactivate`() {
    }
}