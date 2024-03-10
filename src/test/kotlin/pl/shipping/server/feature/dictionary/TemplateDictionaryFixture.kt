package pl.shipping.server.feature.dictionary

import org.springframework.stereotype.Component
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateVariableRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryGroupRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryTypeRepository

@Component
class TemplateDictionaryFixture(
    private var fixedRepo: DictionaryTemplateFixedRepository,
    private var variableRepo: DictionaryTemplateVariableRepository,
    private var groupRepository: DictionaryGroupRepository,
    private var typeRepository: DictionaryTypeRepository,
) {

    fun storeFixedInDb(): DictionaryTemplateFixed {
        return fixedRepo.save(prepareFixedRaw())
    }

    fun prepareFixedRaw(): DictionaryTemplateFixed {
        val group = groupRepository.findAll().first()
        val text = DictionaryTextFixture.createText()
        return DictionaryTemplateFixed(group = group, dictionaryText = text)
    }

    fun prepareVariable(): DictionaryTemplateVariable {
        TODO("Not yet implemented")
//        val group = groupRepository.findAll().first()
//        val text = DictionaryTextFixture.createText()
//        val fixed = DictionaryTemplateVariable(group = group, dictionaryText = text)
//
//        return fixedRepo.save(fixed)
    }

}