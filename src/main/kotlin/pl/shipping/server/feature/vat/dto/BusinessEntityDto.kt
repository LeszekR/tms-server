package pl.shipping.server.feature.vat.dto

import pl.shipping.server.feature.vat.model.BusinessEntity

data class BusinessEntityDto(
        private val accountNumber: String,
        private val vatId: String,
        private val countryCode: String
) : BusinessEntity {
    override fun getAccountNumber(): String = accountNumber
    override fun getVatId(): String = vatId
    override fun getCountryCode(): String = countryCode
}
