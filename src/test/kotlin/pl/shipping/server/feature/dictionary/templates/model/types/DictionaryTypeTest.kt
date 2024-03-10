package pl.shipping.server.feature.dictionary.templates.model.types

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryTypeRepository

class DictionaryTypeTest : IntegrationTest() {


    @Autowired
    lateinit var dictionaryTypeRepository: DictionaryTypeRepository

    @Test
    fun `should have all enum values present in the database`() {
        //given, when
        val allInDb = dictionaryTypeRepository.findAll()
            .map { it.name }
            .toList()

        //then
        assertThat(allInDb).containsExactlyInAnyOrderElementsOf(DictionaryTypeName.values().toList())
    }
}