package pl.shipping.server.feature.dictionary.invoice.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.invoice.model.DictionaryFormPrintFieldIngredient

interface DictionaryFormPrintFieldIngredientRepository: JpaRepository<DictionaryFormPrintFieldIngredient, Int> {
}