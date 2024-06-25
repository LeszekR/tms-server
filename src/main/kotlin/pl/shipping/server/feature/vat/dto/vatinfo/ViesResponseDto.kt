package pl.shipping.server.feature.vat.dto.vatinfo

import java.util.*

data class ViesResponseDto(
        val uid: String,
        val countryCode: String,
        val vatNumber: String,
        val isValid: Boolean,
        val traderName: String?,
        val traderCompanyType: String?,
        val traderAddress: TraderAddressDto?,
        val id: String,
        val date: Date,
        val source: String?
)
