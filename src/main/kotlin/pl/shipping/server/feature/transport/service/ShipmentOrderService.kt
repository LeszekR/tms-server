package pl.shipping.server.feature.transport.service

import org.springframework.data.domain.PageRequest
import org.springframework.data.domain.Pageable
import org.springframework.data.domain.Sort
import org.springframework.stereotype.Service
import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.model.ShipmentTrp
import pl.shipping.server.feature.transport.repository.ShipmentOrderRepository
import pl.shipping.server.feature.transport.repository.ShipmentTrpRepository

@Service
class ShipmentOrderService(
    private val shipmentOrderRepository: ShipmentOrderRepository,
    private val shipmentTrpRepository: ShipmentTrpRepository
) {

    fun getAll(page: Int, size: Int): List<ShipmentOrder> {
        val pageable: Pageable = PageRequest.of(page, size, Sort.Direction.DESC, "created")
        return shipmentOrderRepository.findAll(pageable).content
    }

    fun getTrp(page: Int, size: Int): List<ShipmentTrp> {
        val pageable: Pageable = PageRequest.of(page, size, Sort.Direction.DESC, "created")
        return shipmentTrpRepository.findAll(pageable).content
    }
}