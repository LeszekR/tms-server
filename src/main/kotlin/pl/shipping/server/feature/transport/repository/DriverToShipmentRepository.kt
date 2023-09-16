package pl.shipping.server.feature.transport.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.transport.model.DriverToShipmentOrder

interface DriverToShipmentRepository: JpaRepository<DriverToShipmentOrder, Int>