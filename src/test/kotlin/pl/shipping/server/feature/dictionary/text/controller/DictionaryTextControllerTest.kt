package pl.shipping.server.feature.dictionary.text.controller

import org.hamcrest.Matchers
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.dictionary.InvoiceDictionaryFixture
import pl.shipping.server.feature.dictionary.invoice.repository.SalesInvoiceDictionaryRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class DictionaryTextControllerTest : IntegrationTest() {

    @Autowired
    lateinit var salesRepository: SalesInvoiceDictionaryRepository
    @Autowired
    lateinit var invoiceFixture: InvoiceDictionaryFixture

    lateinit var boss: Employee

    @BeforeEach
    fun prepare() {
        boss = databaseFixture.getEmployees().first { it.userPermission.role == UserRole.szef }
    }

    @AfterEach
    fun cleanupInvoiceDictionaries() {
        salesRepository.deleteAll()
    }

    @Test
    fun `should get text for specified id`() {
        //given
        val salesInvoiceDictionary = invoiceFixture.prepareSalesDictionary()

        //when, then
        apiHelper.getRequest("/dictionary/texts/${salesInvoiceDictionary.dictionaryText?.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.textPl", Matchers.equalTo(salesInvoiceDictionary.dictionaryText!!.textPl)))
            .andExpect(MockMvcResultMatchers.jsonPath("$.textEn", Matchers.equalTo(salesInvoiceDictionary.dictionaryText!!.textEn)))
    }
}