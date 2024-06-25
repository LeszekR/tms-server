package pl.shipping.server.feature.vat.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.vat.api.VatInfoApi
import pl.shipping.server.feature.vat.dto.BusinessEntityDto
import pl.shipping.server.feature.vat.dto.vatinfo.ViesResponseDto
import pl.shipping.server.feature.vat.dto.whitelist.Subject
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import pl.shipping.server.feature.vat.model.BusinessEntity

@Service
class VatInfoService(private val vatInfoApi: VatInfoApi) {

    fun checkWhitelist(entitiesToCheck: List<BusinessEntity>): Map<BusinessEntity, Boolean> {
        val result = vatInfoApi.callWhitelistApi(entitiesToCheck).associateBy { it.identifier }
        return entitiesToCheck.associateWith { hasWhiteListedAccount(it, result[it.getVatId()]) }
    }

    private fun hasWhiteListedAccount(entity: BusinessEntity, searchResult: UserSearchResult?): Boolean {
        return searchResult?.subjects?.stream()
            ?.anyMatch { subject: Subject -> subject.accountNumbers.contains(entity.getAccountNumber()) }
            ?: false
    }

    fun getDataFromVies(entityDto: BusinessEntityDto): ViesResponseDto? {
        return vatInfoApi.callVies(entityDto)
    }
}
