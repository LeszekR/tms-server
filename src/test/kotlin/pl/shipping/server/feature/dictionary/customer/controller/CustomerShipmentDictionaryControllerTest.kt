package pl.shipping.server.feature.dictionary.customer.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.dictionary.DictionaryFixture
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.customer.repository.CustomerShipmentDictionaryRepository
import pl.shipping.server.feature.dictionary.text.repository.DictionaryTextRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class CustomerShipmentDictionaryControllerTest : IntegrationTest() {
    private val baseUrl = "/${DictionaryShared.ROOT_PATH}/customer"

    @Autowired
    lateinit var repository: CustomerShipmentDictionaryRepository

    @Autowired
    lateinit var dictionaryFixture: DictionaryFixture

    @Autowired
    lateinit var textRepository: DictionaryTextRepository

    lateinit var boss: Employee

    @BeforeEach
    fun prepare() {
        boss = databaseFixture.getEmployees().first { it.userPermission.role == UserRole.szef }
    }

    @Test
    fun `should get list`() {
        //given
        val customer = databaseFixture.insertCustomer()
        dictionaryFixture.storeCustomerShipmentDictionaryInDb(customer)

        val count = repository.count().toInt()

        //when, then
        apiHelper.getRequest(baseUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(count)))
    }

    @Test
    fun `should save`() {
        //given
        val customer = databaseFixture.insertCustomer()
        val initialDictionaryCount = repository.count()
        val initialTextCount = textRepository.count()

        val newToSave = dictionaryFixture.prepareCustomerShipmentDictionary(customer)

        //when
        apiHelper.postRequest(baseUrl, newToSave, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        //then
        assertThat(repository.count()).isEqualTo(initialDictionaryCount + 1)
        assertThat(textRepository.count()).isEqualTo(initialTextCount + 1)
    }

    @Test
    fun `should update`() {
        //given
        val customer = databaseFixture.insertCustomer()
        val existing = dictionaryFixture.storeCustomerShipmentDictionaryInDb(customer)

        val initialDictionaryCount = repository.count()
        val initialTextCount = textRepository.count()


        apiHelper.postRequest(baseUrl, existing, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.id").value(existing.id!!))

        //then
        assertThat(repository.count()).isEqualTo(initialDictionaryCount)
        assertThat(textRepository.count()).isEqualTo(initialTextCount)
    }

    @Test
    fun `should delete`() {
        //given
        val customer = databaseFixture.insertCustomer()
        val toDelete = dictionaryFixture.storeCustomerShipmentDictionaryInDb(customer)

        val initialDictionaryCount = repository.count()
        val initialTextCount = textRepository.count()

        //when
        apiHelper.deleteRequest("$baseUrl/${toDelete.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(repository.count()).isEqualTo(initialDictionaryCount - 1)
        assertThat(textRepository.count()).isEqualTo(initialTextCount - 1)
    }
}