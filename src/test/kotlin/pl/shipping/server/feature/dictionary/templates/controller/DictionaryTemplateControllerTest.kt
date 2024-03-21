package pl.shipping.server.feature.dictionary.templates.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Disabled
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.dictionary.DictionaryFixture
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateVariableRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryGroupRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryTypeRepository
import pl.shipping.server.feature.dictionary.text.repository.DictionaryTextRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class DictionaryTemplateControllerTest : IntegrationTest() {

    private val baseUrl = "/${DictionaryShared.ROOT_PATH}/templates"
    private val fixedUrl = "$baseUrl/${DictionaryShared.FIXED_PATH}"
    private val variableUrl = "$baseUrl/${DictionaryShared.VARIABLE_PATH}"

    @Autowired
    lateinit var dictionaryFixture:  DictionaryFixture
    @Autowired
    lateinit var textRepository: DictionaryTextRepository

    @Autowired
    lateinit var fixedRepository: DictionaryTemplateFixedRepository
    @Autowired
    lateinit var variableRepository: DictionaryTemplateVariableRepository

    @Autowired
    lateinit var dictionaryTypeRepository: DictionaryTypeRepository
    @Autowired
    lateinit var dictionaryGroupRepository: DictionaryGroupRepository

    lateinit var boss: Employee

    @BeforeEach
    fun setUp() {
        boss = databaseFixture.getEmployees().first { it.userPermission.role == UserRole.szef }
    }

    @AfterEach
    fun tearDown() {
        fixedRepository.deleteAll()
    }

    @Test
    fun `should get list of fixed dictionaries`() {
        //given
        dictionaryFixture.storeFixedInDb()
        val count = fixedRepository.count().toInt()

        //when, then
        apiHelper.getRequest(fixedUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(count)))
    }

    @Test
    fun `should save fixed dictionary`() {
        //given
        val toSave = dictionaryFixture.prepareFixedRaw()

        val fixedCount = fixedRepository.count()
        val textCount = textRepository.count()

        //when
        apiHelper.postRequest(fixedUrl, toSave, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(fixedRepository.count()).isEqualTo(fixedCount + 1)
        assertThat(textRepository.count()).isEqualTo(textCount + 1)
    }

    @Test
    fun `should update fixed dictionary`() {
        //given
        val existing = dictionaryFixture.storeFixedInDb()

        val fixedCount = fixedRepository.count()
        val textCount = textRepository.count()

        val updated = existing.copy(dictionaryText = existing.dictionaryText.copy(textPl = "nowy"))

        //when
        apiHelper.postRequest(fixedUrl, updated, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(fixedRepository.count()).isEqualTo(fixedCount)
        assertThat(textRepository.count()).isEqualTo(textCount)
    }

    @Test
    fun `should delete fixed`() {
        //given
        val toDelete = dictionaryFixture.storeFixedInDb()

        val fixedCount = fixedRepository.count()
        val textCount = textRepository.count()

        //when
        apiHelper.deleteRequest("$fixedUrl/${toDelete.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(fixedRepository.count()).isEqualTo(fixedCount - 1)
        assertThat(textRepository.count()).isEqualTo(textCount - 1)
    }


    @Test
    fun `should get list of variable dictionaries`() {
        //given
        val customer = databaseFixture.insertCustomer()
        dictionaryFixture.storeVariableInDb(customer)

        val expectedSize = variableRepository.count().toInt()

        //when, then
        apiHelper.getRequest(variableUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(expectedSize)))
    }

    @Test
    fun `should save variable dictionary`() {
        //given
        val customer = databaseFixture.insertCustomer()
        val toSave = dictionaryFixture.prepareVariable(customer)

        val initialSize = variableRepository.count()

        //when
        apiHelper.postRequest(variableUrl, toSave, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(variableRepository.count()).isEqualTo(initialSize + 1)
    }

    @Test
    @Disabled("needs discussion to determine the update edge case")
    fun `should update variable dictionary`() {
    }

    @Test
    fun `should delete variable`() {
        //given
        val customer = databaseFixture.insertCustomer()
        val toDelete = dictionaryFixture.storeVariableInDb(customer)

        val dictionaryCount = variableRepository.count()
        val textCount = textRepository.count()

        //when
        apiHelper.deleteRequest("$variableUrl/${toDelete.id}", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(variableRepository.count()).isEqualTo(dictionaryCount - 1)
        assertThat(textRepository.count()).isEqualTo(textCount - 1)
    }

    @Test
    fun `should get all dictionary groups`() {
        //given
       val expectedNumberOfGroups = dictionaryGroupRepository.count().toInt()

        //when
        apiHelper.getRequest("$baseUrl/groups", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(expectedNumberOfGroups)))
    }

    @Test
    fun `should get all dictionary types`() {
        //given
        val expectedNumberOfTypes = dictionaryTypeRepository.count().toInt()

        //when
        apiHelper.getRequest("$baseUrl/types", boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(expectedNumberOfTypes)))
    }
}