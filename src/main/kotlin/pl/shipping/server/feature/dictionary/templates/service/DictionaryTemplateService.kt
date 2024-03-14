package pl.shipping.server.feature.dictionary.templates.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateVariableRepository

@Service
class DictionaryTemplateService(
    private val fixedRepository: DictionaryTemplateFixedRepository,
    private val variableRepository: DictionaryTemplateVariableRepository,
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
}