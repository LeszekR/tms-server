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
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.TemplateDictionaryFixture
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee

class DictionaryTemplateControllerTest : IntegrationTest() {

    private val baseUrl = "/${DictionaryShared.ROOT_PATH}/templates"
    private val fixedUrl = "$baseUrl/fixed"

    @Autowired
    lateinit var templateFixture:  TemplateDictionaryFixture
    @Autowired
    lateinit var textRepository: DictionaryTemplateFixedRepository

    @Autowired
    lateinit var fixedRepository: DictionaryTemplateFixedRepository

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
        templateFixture.storeFixedInDb()
        val count = fixedRepository.count().toInt()

        //when, then
        apiHelper.getRequest(fixedUrl, boss)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(count)))
    }

    @Test
    fun `should save fixed dictionary`() {
        //given
        val toSave = templateFixture.prepareFixedRaw()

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
        val existing = templateFixture.storeFixedInDb()

        val fixedCount = fixedRepository.count()
        val textCount = textRepository.count()

        val updated = existing.copy(dictionaryText = existing.dictionaryText?.copy(textPl = "nowy"))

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
        val toDelete = templateFixture.storeFixedInDb()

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
    @Disabled("client crud needs to be prepared first")
    fun `should get list of variable dictionaries`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should save variable dictionary`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should update variable dictionary`() {
    }

    @Test
    @Disabled("client crud needs to be prepared first")
    fun `should delete variable`() {
    }
}