package pl.shipping.server.feature.dictionary.client.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.dictionary.client.model.ClientShipmentText
import pl.shipping.server.feature.dictionary.client.repository.ClientShipmentTextRepository

@Service
class ClientShipmentTextService(private val repository: ClientShipmentTextRepository) {
    fun getList(): List<ClientShipmentText> {
        return repository.findAll()
    }

    fun upsert(entity: ClientShipmentText): ClientShipmentText {
        return repository.save(entity)
    }

    fun delete(id: Int) {
        repository.deleteById(id)
    }
}