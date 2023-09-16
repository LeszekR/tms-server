package pl.shipping.server.feature.transport.service

import jakarta.transaction.Transactional
import org.springframework.data.domain.PageRequest
import org.springframework.data.domain.Pageable
import org.springframework.data.domain.Sort
import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import pl.shipping.server.feature.transport.dto.ShipmentTransportDto
import pl.shipping.server.feature.transport.exception.ShipmentOrderException
import pl.shipping.server.feature.transport.repository.ShipmentOrderRepository
import pl.shipping.server.feature.transport.repository.ShipmentTransportRepository
import java.time.LocalDateTime

@Service
class ShipmentService(
    private val shipmentOrderRepository: ShipmentOrderRepository,
    private val shipmentTransportRepository: ShipmentTransportRepository,
) {

    fun getAll(page: Int, size: Int): List<ShipmentTransportDto> {
        val pageable: Pageable = PageRequest.of(page, size, Sort.Direction.DESC, "created")
        return shipmentTransportRepository.findAll(pageable).content.map { ShipmentTransportDto.of(it) }
    }

    @Transactional
    fun save(shipmentTransportDto: ShipmentTransportDto): ShipmentTransportDto {
        val shipment = shipmentOrderRepository.save(shipmentTransportDto.shipmentOrderDto.toOrder())
        val transport = shipmentTransportRepository.save(shipmentTransportDto.toShipmentTransport(shipment))

        return ShipmentTransportDto.of(transport)
    }

    fun cancel(id: Int) {
        val shipmentToCancel = shipmentOrderRepository.findByIdOrNull(id) ?: throw ShipmentOrderException("Zlecenie o takim numerze nie istnieje")
        shipmentOrderRepository.save(shipmentToCancel.copy(cancellationDate = LocalDateTime.now()))
    }
}