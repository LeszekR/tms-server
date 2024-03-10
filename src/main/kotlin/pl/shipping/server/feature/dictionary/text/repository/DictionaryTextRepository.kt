package pl.shipping.server.feature.dictionary.text.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.text.model.DictionaryText

interface DictionaryTextRepository: JpaRepository<DictionaryText, Int> {
}