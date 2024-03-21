package pl.shipping.server.feature.dictionary.templates.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryGroup
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryType
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateVariableRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryGroupRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryTypeRepository

@Service
class DictionaryTemplateService(
    private val fixedRepository: DictionaryTemplateFixedRepository,
    private val variableRepository: DictionaryTemplateVariableRepository,
    private val dictionaryGroupRepository: DictionaryGroupRepository,
    private val dictionaryTypeRepository: DictionaryTypeRepository,
) {
    fun getFixed(): List<DictionaryTemplateFixed> {
       return fixedRepository.findAll()
    }

    fun upsertFixed(entity: DictionaryTemplateFixed): DictionaryTemplateFixed {
      return fixedRepository.save(entity)
    }

    fun deleteFixed(id: Int) {
       fixedRepository.deleteById(id)
    }

    fun getVariable(): List<DictionaryTemplateVariable> {
       return variableRepository.findAll()
    }

    fun upsertVariable(entity: DictionaryTemplateVariable): DictionaryTemplateVariable {
       return variableRepository.save(entity)
    }

    fun deleteVariable(id: Int) {
        variableRepository.deleteById(id)
    }

    fun getGroups(): List<DictionaryGroup> {
      return dictionaryGroupRepository.findAll()
    }

    fun getTypes(): List<DictionaryType> {
        return dictionaryTypeRepository.findAll()
    }
}