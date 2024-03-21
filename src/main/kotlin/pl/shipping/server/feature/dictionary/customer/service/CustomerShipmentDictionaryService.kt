package pl.shipping.server.feature.dictionary.customer.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.dictionary.customer.model.CustomerShipmentDictionary
import pl.shipping.server.feature.dictionary.customer.repository.CustomerShipmentDictionaryRepository

@Service
class CustomerShipmentDictionaryService(private val repository: CustomerShipmentDictionaryRepository) {
    fun getList(): List<CustomerShipmentDictionary> {
        return repository.findAll()
    }

    fun upsert(entity: CustomerShipmentDictionary): CustomerShipmentDictionary {
        return repository.save(entity)
    }

    fun delete(id: Int) {
        repository.deleteById(id)
    }
}