package pl.shipping.server.feature.transport.controller

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.model.ShipmentTransport
import pl.shipping.server.feature.transport.service.ShipmentService

@RestController
@RequestMapping("shipment")
class ShipmentController(private val shipmentService: ShipmentService) {

    @GetMapping("orders")
    fun getOrders(): List<ShipmentOrder> {
        return shipmentService.getOrders()
    }

    @GetMapping("transports")
    fun getTransports(): List<ShipmentTransport> {
        return shipmentService.getTransports()
    }
}