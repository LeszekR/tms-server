package pl.shipping.server.feature.transport.dto

import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import java.time.LocalDateTime

data class ShipmentOrderDto(
    val id: Int?,
    val correctiveInvoiceNumber: Short?,
    val temporaryNumber: Int?,
    val type: String,
    val published: LocalDateTime = LocalDateTime.now(),
    val created: LocalDateTime = LocalDateTime.now(),
    val cancellationDate: LocalDateTime? = null,
    val client: Contractor,
    val carrier: Contractor? = null,
    val subContractor: Contractor? = null,
    val shipmentNumber: String? = null,
    val clientPrice: Float? = null,
    val clientCurrency: String? = null,
    val clientWalType: String? = null,
    val clientVat: Float? = null,
    val clientPaymentDays: Short? = null,
    val carrierPrice: Float? = null,
    val carrierCurrency: String? = null,
    val carrierWalType: String? = null,
    val carrierVat: Float? = null,
    val carrierPaymentDays: Short? = null,
    val carRegistration: String? = null,
    val trailerRegistration: String? = null,
    val additionalRemarks: String? = null,
    val spedKli: Int? = null,
    val spedAuto: Int? = null,
    val fee: Float? = 0F,
    val minus: Boolean = false,
) {

    fun toOrder(): ShipmentOrder {
        return ShipmentOrder(
            id,
            correctiveInvoiceNumber,
            temporaryNumber,
            type,
            published,
            created,
            cancellationDate,
            client,
            carrier,
            subContractor,
            shipmentNumber,
            clientPrice,
            clientCurrency,
            clientWalType,
            clientVat,
            clientPaymentDays,
            carrierPrice,
            carrierCurrency,
            carrierWalType,
            carrierVat,
            carrierPaymentDays,
            carRegistration,
            trailerRegistration,
            additionalRemarks,
            spedKli,
            spedAuto,
            fee,
            minus
        )
    }

    companion object {
        fun of(source: ShipmentOrder): ShipmentOrderDto {
            return ShipmentOrderDto(
                source.id,
                source.correctiveInvoiceNumber,
                source.temporaryNumber,
                source.type,
                source.published,
                source.created,
                source.cancellationDate,
                source.client,
                source.carrier,
                source.subContractor,
                source.shipmentNumber,
                source.clientPrice,
                source.clientCurrency,
                source.clientWalType,
                source.clientVat,
                source.clientPaymentDays,
                source.carrierPrice,
                source.carrierCurrency,
                source.carrierWalType,
                source.carrierVat,
                source.carrierPaymentDays,
                source.carRegistration,
                source.trailerRegistration,
                source.additionalRemarks,
                source.spedKli,
                source.spedAuto,
                source.fee,
                source.minus,
            )
        }
    }
}


