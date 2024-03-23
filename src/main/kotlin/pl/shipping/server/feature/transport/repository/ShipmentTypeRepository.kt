package pl.shipping.server.feature.transport.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.transport.model.ShipmentType

interface ShipmentTypeRepository : JpaRepository<ShipmentType, Int> {

    fun findByName(name: String): ShipmentType
}