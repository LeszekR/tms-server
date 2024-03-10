package pl.shipping.server.feature.dictionary.client.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.dictionary.client.model.ClientShipmentText

interface ClientShipmentTextRepository: JpaRepository<ClientShipmentText, Int> {
}