package pl.shipping.server.feature.dictionary.templates.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryGroup
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryType
import pl.shipping.server.feature.dictionary.templates.service.DictionaryTemplateService

@RestController
@RequestMapping(DictionaryShared.ROOT_PATH + "/templates")
class DictionaryTemplateController(private val service: DictionaryTemplateService) {

    @GetMapping(DictionaryShared.FIXED_PATH)
    fun getFixed(): List<DictionaryTemplateFixed> {
        return service.getFixed()
    }

    @PostMapping(DictionaryShared.FIXED_PATH)
    fun upsertFixed(@RequestBody entity: DictionaryTemplateFixed): DictionaryTemplateFixed {
        return service.upsertFixed(entity)
    }

    @DeleteMapping(DictionaryShared.FIXED_PATH + "/{id}")
    fun deleteFixed(@PathVariable id: Int) {
        return service.deleteFixed(id)
    }

    @GetMapping(DictionaryShared.VARIABLE_PATH)
    fun getVariable(): List<DictionaryTemplateVariable> {
        return service.getVariable()
    }

    @PostMapping(DictionaryShared.VARIABLE_PATH)
    fun upsertVariable(@RequestBody entity: DictionaryTemplateVariable): DictionaryTemplateVariable {
        return service.upsertVariable(entity)
    }

    @DeleteMapping(DictionaryShared.VARIABLE_PATH + "/{id}")
    fun deleteVariable(@PathVariable id: Int) {
        service.deleteVariable(id)
    }

    @GetMapping("groups")
    fun getGroups(): List<DictionaryGroup> {
        return service.getGroups()
    }

    @GetMapping("types")
    fun getTypes(): List<DictionaryType> {
        return service.getTypes()
    }
}