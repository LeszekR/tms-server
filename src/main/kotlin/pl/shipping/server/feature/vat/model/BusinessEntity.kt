package pl.shipping.server.feature.vat.model

interface BusinessEntity {

    fun getAccountNumber(): String

    fun getVatId(): String

    fun getCountryCode(): String
}
