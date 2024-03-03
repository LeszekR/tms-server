package pl.shipping.server.feature.vat.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import pl.shipping.server.feature.vat.api.VatApi
import pl.shipping.server.feature.vat.dto.whitelist.Subject
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import pl.shipping.server.feature.vat.model.BusinessEntity

@Service
class VatService(private val vatApi: VatApi) {

//    @Scheduled(cron = "0 0 1 * * *") todo #16 complete
//    private fun validateAllActiveContractors() {
//       val contractorRepository.findByDeleted(false)
//        val result = vatApi.checkVat(activeContractors)
//    }


    fun checkVat(vatId: String): Boolean {
        return vatApi.checkVatId(vatId)
    }

    fun checkContractor(contractor: Contractor): Boolean {
        return checkVat(contractor.vatId)
    }

    fun checkWhitelist(entitiesToCheck: List<BusinessEntity>): Map<BusinessEntity, Boolean> {
        val result = vatApi.whiteListCheck(entitiesToCheck).associateBy { it.identifier }
        return entitiesToCheck.associateWith { hasWhiteListedAccount(it, result[it.getVatId()]) }
    }

    protected fun hasWhiteListedAccount(entity: BusinessEntity, searchResult: UserSearchResult?): Boolean {
        if (searchResult == null || searchResult.isIncorrect()) {
            return false
        }

        return searchResult.subjects?.stream()
            ?.anyMatch { subject: Subject -> subject.accountNumbers.contains(entity.getAccountNumber()) }
            ?: false
    }
}
