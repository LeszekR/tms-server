package pl.shipping.server.feature.vat.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.contractor.model.Contractor
import pl.shipping.server.feature.vat.api.VatApi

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
}
