package pl.shipping.server.feature.company.dto

import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.model.SupportedCountry
import pl.shipping.server.feature.user.external.contractor.model.Contractor

class CompanyDetailsDto(
    val foreignCurrenciesUsed: List<Currency>,
    val contractor: Contractor,
) {
    fun getCountry(): SupportedCountry {
        return contractor.office
            ?.cityToZipCode?.zipCode
            ?.country?.countryCode
            ?.let { SupportedCountry.values[it] }

        //PL by default TODO #49
            ?: SupportedCountry.PL
    }
}