package pl.shipping.server.feature.dictionary.invoice.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.dictionary.DictionaryFixture
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.InvoiceDictionaryFixture
import pl.shipping.server.feature.dictionary.invoice.model.CostInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.model.SalesInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.repository.CostInvoiceDictionaryRepository
import pl.shipping.server.feature.dictionary.invoice.repository.SalesInvoiceDictionaryRepository
import pl.shipping.server.feature.dictionary.text.repository.DictionaryTextRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class InvoiceDictionaryControllerTest : IntegrationTest() {

    val baseUrl = "/${DictionaryShared.ROOT_PATH}/invoices"
    val salesUrl = "${baseUrl}/${DictionaryShared.INVOICE_SALES_PATH}"
    val costsUrl = "${baseUrl}/${DictionaryShared.INVOICE_COSTS_PATH}"

    @Autowired
    lateinit var costRepository: CostInvoiceDictionaryRepository

    @Autowired
    lateinit var salesRepository: SalesInvoiceDictionaryRepository

    @Autowired
    lateinit var textRepository: DictionaryTextRepository

    @Autowired
    lateinit var invoiceFixture: InvoiceDictionaryFixture

    lateinit var boss: Employee

    @BeforeEach
    fun prepare() {
        boss = databaseFixture.getEmployees().first { it.userPermission.role == UserRole.szef }
    }

    @AfterEach
    fun cleanupInvoiceDictionaries() {
        costRepository.deleteAll()
        salesRepository.deleteAll()
    }

    @Test
    fun `should get sales invoice dictionaries`() {
        //given
        invoiceFixture.prepareSalesDictionary()
        assertThat(salesRepository.count()).isEqualTo(1L)

        //when, then
        apiHelper.getRequest(salesUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(1)))
    }

    @Test
    fun `should insert sales invoice dictionary`() {
        //given
        val initialDictionaryCount = salesRepository.count()
        val initialTextCount = textRepository.count()

        val newToSave =
            SalesInvoiceDictionary(dictionaryText = DictionaryFixture.createText(), accountAssign = "assigned")

        //when
        apiHelper.postRequest(salesUrl, newToSave, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        //then
        assertThat(salesRepository.count()).isEqualTo(initialDictionaryCount + 1)
        assertThat(textRepository.count()).isEqualTo(initialTextCount + 1)
    }

    @Test
    fun `should update sales invoice dictionary`() {
        //given
        val existingToUpdate = invoiceFixture.prepareSalesDictionary()

        val initialDictionaryCount = salesRepository.count()
        val initialTextCount = textRepository.count()

        //when
        apiHelper.postRequest(salesUrl, existingToUpdate, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        //then
        assertThat(salesRepository.count()).isEqualTo(initialDictionaryCount)
        assertThat(textRepository.count()).isEqualTo(initialTextCount)
    }

    @Test
    fun `should delete sales invoice dictionary`() {
        //given
        val toDelete = invoiceFixture.prepareSalesDictionary()
        val initialDictionaryCount = salesRepository.count()
        val initialTextCount = textRepository.count()

        //when
        apiHelper.deleteRequest("$salesUrl/${toDelete.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(salesRepository.count()).isEqualTo(initialDictionaryCount - 1)
        assertThat(textRepository.count()).isEqualTo(initialTextCount - 1)
    }

    @Test
    fun `should get costs invoice dictionaries`() {
        //given
        invoiceFixture.prepareCostDictionary()
        assertThat(costRepository.count()).isEqualTo(1L)

        //when, then
        apiHelper.getRequest(costsUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(1)))
    }

    @Test
    fun `should insert costs invoice dictionary`() {
        //given
        val initialDbCount = costRepository.count()
        val newToSave =
            CostInvoiceDictionary(dictionaryText = DictionaryFixture.createText(), accountAssign = "assigned")

        //when
        apiHelper.postRequest(costsUrl, newToSave, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        //then
        assertThat(costRepository.count()).isEqualTo(initialDbCount + 1)
    }

    @Test
    fun `should update costs invoice dictionary`() {
        //given
        val existingToUpdate = invoiceFixture.prepareCostDictionary()

        val initialDictionaryCount = costRepository.count()
        val initialTextCount = textRepository.count()

        //when
        apiHelper.postRequest(costsUrl, existingToUpdate, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        //then
        assertThat(costRepository.count()).isEqualTo(initialDictionaryCount)
        assertThat(textRepository.count()).isEqualTo(initialTextCount)
    }

    @Test
    fun `should delete costs invoice dictionary`() {
        //given
        val toDelete = invoiceFixture.prepareCostDictionary()

        val initialDictionaryCount = costRepository.count()
        val initialTextCount = textRepository.count()

        //when
        apiHelper.deleteRequest("$costsUrl/${toDelete.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(costRepository.count()).isEqualTo(initialDictionaryCount - 1)
        assertThat(textRepository.count()).isEqualTo(initialTextCount - 1)
    }
}