package pl.shipping.server.feature.transport.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.model.ShipmentTransport
import pl.shipping.server.feature.transport.repository.ShipmentOrderRepository
import pl.shipping.server.feature.transport.repository.ShipmentTransportRepository

@Service
class ShipmentService(
    private val shipmentOrderRepository: ShipmentOrderRepository,
    private val shipmentTransportRepository: ShipmentTransportRepository,
) {

    fun getOrders(): List<ShipmentOrder> {
        return shipmentOrderRepository.findAll()
    }

    fun getTransports(): List<ShipmentTransport> {
        return shipmentTransportRepository.findAll()
    }
}