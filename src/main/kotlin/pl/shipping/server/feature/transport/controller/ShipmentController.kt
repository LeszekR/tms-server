package pl.shipping.server.feature.transport.controller

import lombok.RequiredArgsConstructor
import org.springframework.http.HttpStatus
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.transport.dto.ShipmentTransportDto
import pl.shipping.server.feature.transport.service.ShipmentService

@RestController
@RequestMapping("shipment")
@RequiredArgsConstructor
class ShipmentController(private val shipmentService: ShipmentService) {

    @GetMapping
    fun getAll(
        @RequestParam(required = false, defaultValue = "0") page: Int,
        @RequestParam(required = false, defaultValue = "10") size: Int
    ): ResponseEntity<List<ShipmentTransportDto>> {
        return if (size > MAX_REQUEST_SIZE) requestTooLarge
        else ResponseEntity.ok(shipmentService.getAll(page, size))
    }

    @PostMapping
    fun save(@RequestBody orderDto: ShipmentTransportDto): ShipmentTransportDto {
        return shipmentService.save(orderDto)
    }

    @DeleteMapping("{id}")
    fun cancel(@PathVariable id: Int) {
        shipmentService.cancel(id)
    }

    companion object {
        const val MAX_REQUEST_SIZE = 200
        private val requestTooLarge: ResponseEntity<List<ShipmentTransportDto>> = ResponseEntity
                .status(HttpStatus.PAYLOAD_TOO_LARGE)
                .build()
    }
}