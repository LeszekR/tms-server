package pl.shipping.server.feature.dictionary.templates.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed

interface DictionaryTemplateFixedRepository: JpaRepository<DictionaryTemplateFixed, Int> {
}