package pl.shipping.server.feature.transport.dto

import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.model.ShipmentTransport
import java.time.LocalDate
import java.time.LocalTime

data class ShipmentTransportDto(
    val id: Int? = null,
    val shipmentOrderDto: ShipmentOrderDto,
    val market: String? = null,
    val vehicleOwner: String? = null,
    val trailerType: String? = null,
    val cargo: String? = null,
    val referenceNumber: String? = null,
    val loadPostalCode: String? = null,
    val loadAddress: String? = null,
    val loadClientEndDate: LocalDate? = null,
    val loadClientEndTime: LocalTime? = null,
    val loadCarrierEndDate: LocalDate? = null,
    val loadCarrierEndTime: LocalTime? = null,
    val unloadPostalCode: String? = null,
    val unloadAddress: String? = null,
    val unloadClientEndDate: LocalDate? = null,
    val unloadClientEndTime: LocalTime? = null,
    val unloadCarrierEndDate: LocalDate? = null,
    val unloadCarrierEndTime: LocalTime? = null,
) {
    fun toShipmentTransport(stored: ShipmentOrder?): ShipmentTransport {
        val order: ShipmentOrder = stored ?: shipmentOrderDto.toOrder()

        return ShipmentTransport(
            id = id,
            shipmentOrder = order,
            market = market,
            vehicleOwner = vehicleOwner,
            trailerType = trailerType,
            cargo = cargo,
            referenceNumber = referenceNumber,
            loadPostalCode = loadPostalCode,
            loadAddress = loadAddress,
            loadClientEndDate = loadClientEndDate,
            loadClientEndTime = loadClientEndTime,
            loadCarrierEndDate = loadCarrierEndDate,
            loadCarrierEndTime = loadCarrierEndTime,
            unloadPostalCode = unloadPostalCode,
            unloadAddress = unloadAddress,
            unloadClientEndDate = unloadClientEndDate,
            unloadClientEndTime = unloadClientEndTime,
            unloadCarrierEndDate = unloadCarrierEndDate,
            unloadCarrierEndTime = unloadCarrierEndTime
        )
    }

    companion object {
        fun of(source: ShipmentTransport): ShipmentTransportDto {
            return ShipmentTransportDto(
                source.id,
                ShipmentOrderDto.of(source.shipmentOrder),
                source.market,
                source.vehicleOwner,
                source.trailerType,
                source.cargo,
                source.referenceNumber,
                source.loadPostalCode,
                source.loadAddress,
                source.loadClientEndDate,
                source.loadClientEndTime,
                source.loadCarrierEndDate,
                source.loadCarrierEndTime,
                source.unloadPostalCode, source.unloadAddress,
                source.loadClientEndDate,
                source.unloadClientEndTime,
                source.unloadCarrierEndDate,
                source.unloadCarrierEndTime
            )
        }
    }
}