package pl.shipping.server.feature.dictionary.client.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.client.model.ClientShipmentText
import pl.shipping.server.feature.dictionary.client.service.ClientShipmentTextService

@RestController
@RequestMapping(DictionaryShared.ROOT_PATH + "/client")
class ClientShipmentTextController(private val service: ClientShipmentTextService) {

    @GetMapping
    fun getList(): List<ClientShipmentText> {
        return service.getList()
    }

    @PostMapping
    fun upsert(@RequestBody entity: ClientShipmentText): ClientShipmentText {
        return service.upsert(entity)
    }

    @DeleteMapping("{id}")
    fun delete(@PathVariable id: Int) {
        service.delete(id)
    }
}