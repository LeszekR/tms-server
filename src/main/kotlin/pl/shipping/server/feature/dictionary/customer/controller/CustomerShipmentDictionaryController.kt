package pl.shipping.server.feature.dictionary.customer.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.customer.model.CustomerShipmentDictionary
import pl.shipping.server.feature.dictionary.customer.service.CustomerShipmentDictionaryService

@RestController
@RequestMapping(DictionaryShared.ROOT_PATH + "/customer")
class CustomerShipmentDictionaryController(private val service: CustomerShipmentDictionaryService) {

    @GetMapping
    fun getList(): List<CustomerShipmentDictionary> {
        return service.getList()
    }

    @PostMapping
    fun upsert(@RequestBody entity: CustomerShipmentDictionary): CustomerShipmentDictionary {
        return service.upsert(entity)
    }

    @DeleteMapping("{id}")
    fun delete(@PathVariable id: Int) {
        service.delete(id)
    }
}