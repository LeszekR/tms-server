package pl.shipping.server.feature.dictionary.text.controller

import org.springframework.data.repository.findByIdOrNull
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.text.model.DictionaryText
import pl.shipping.server.feature.dictionary.text.repository.DictionaryTextRepository

@RestController
@RequestMapping(DictionaryShared.ROOT_PATH + "/texts")
class DictionaryTextController(private val dictionaryTextRepository: DictionaryTextRepository) {

    @GetMapping("{id}")
    fun getText(@PathVariable id: Int): DictionaryText? {
        return dictionaryTextRepository.findByIdOrNull(id)
    }
}
