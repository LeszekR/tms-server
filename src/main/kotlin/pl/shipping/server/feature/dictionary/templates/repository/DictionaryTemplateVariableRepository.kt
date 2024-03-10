package pl.shipping.server.feature.dictionary.templates.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable

interface DictionaryTemplateVariableRepository: JpaRepository<DictionaryTemplateVariable, Int> {
}