package pl.shipping.server.feature.dictionary.customer.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.customer.model.CustomerShipmentDictionary

interface CustomerShipmentDictionaryRepository: JpaRepository<CustomerShipmentDictionary, Int> {
}