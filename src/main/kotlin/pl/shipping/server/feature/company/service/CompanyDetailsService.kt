package pl.shipping.server.feature.company.service

import jakarta.transaction.Transactional
import org.springframework.stereotype.Service
import pl.shipping.server.feature.company.dto.CompanyDetailsDto
import pl.shipping.server.feature.company.model.CompanyDetails
import pl.shipping.server.feature.company.repository.CompanyDetailsRepository
import pl.shipping.server.feature.user.external.contractor.repository.ContractorRepository

@Service
class CompanyDetailsService(
    private val companyDetailsRepository: CompanyDetailsRepository,
    private val contractorRepository: ContractorRepository
) {

    fun getDetails(): CompanyDetailsDto? {
        return companyDetailsRepository.findAll().firstOrNull()
            ?.let {
                val contractor = contractorRepository.findById(it.contractorId).get()
                CompanyDetailsDto(it.foreignCurrenciesUsed, contractor)
            }
    }

    @Transactional
    fun saveDetails(companyDetails: CompanyDetailsDto) {
        companyDetailsRepository.deleteAll()
        val newEntry = CompanyDetails(companyDetails.contractor.id!!, companyDetails.foreignCurrenciesUsed)
        companyDetailsRepository.save(newEntry)
    }
}