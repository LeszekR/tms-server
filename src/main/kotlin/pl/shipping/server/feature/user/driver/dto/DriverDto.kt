package pl.shipping.server.feature.user.driver.dto

import pl.shipping.server.feature.user.driver.model.DriverToShipmentOrder

data class DriverDto (
   val id: Int?,
   val firstName: String,
   val lastName: String,
   val document: String,
   val drivingLicence: String,
) {

    companion object {
        fun of(driverToShipmentOrder: DriverToShipmentOrder): DriverDto {
            return DriverDto(driverToShipmentOrder.id, driverToShipmentOrder.firstName, driverToShipmentOrder.lastName, driverToShipmentOrder.document, driverToShipmentOrder.drivingLicence)
        }
    }
}