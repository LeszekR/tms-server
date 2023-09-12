package pl.shipping.server.feature.transport.controller

import lombok.RequiredArgsConstructor
import org.springframework.http.HttpStatus
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.service.ShipmentOrderService

@RestController
@RequestMapping("shipment")
@RequiredArgsConstructor
class ShipmentOrderController( private val shipmentOrderService: ShipmentOrderService) {

    @GetMapping("order")
    fun getAll(
        @RequestParam(required = false, defaultValue = "0") page: Int,
        @RequestParam(required = false, defaultValue = "10") size: Int
    ): ResponseEntity<List<ShipmentOrder>> {
        return if (size > MAX_REQUEST_SIZE) {
            ResponseEntity
                .status(HttpStatus.PAYLOAD_TOO_LARGE)
                .build()
        } else ResponseEntity.ok(shipmentOrderService.getAll(page, size))
    }

    companion object {
        const val MAX_REQUEST_SIZE = 200
    }
}