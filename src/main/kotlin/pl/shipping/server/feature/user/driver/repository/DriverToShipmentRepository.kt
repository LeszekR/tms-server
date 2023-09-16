package pl.shipping.server.feature.user.driver.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.driver.model.DriverToShipmentOrder

interface DriverToShipmentRepository: JpaRepository<DriverToShipmentOrder, Int>