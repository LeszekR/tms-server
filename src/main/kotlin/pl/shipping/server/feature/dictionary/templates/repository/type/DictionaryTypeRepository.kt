package pl.shipping.server.feature.dictionary.templates.repository.type

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryType

interface DictionaryTypeRepository: JpaRepository<DictionaryType, Int> {
}