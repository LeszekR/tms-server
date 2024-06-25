package pl.shipping.server.feature.user.external.contractor.service

import jakarta.transaction.Transactional
import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import pl.shipping.server.feature.user.external.contractor.repository.ContractorRepository
import pl.shipping.server.feature.user.external.driver.exception.DriverException

@Service
class ContractorService(
    private val contractorRepository: ContractorRepository,
) {

    fun getList(activeOnly: Boolean): List<Contractor> {
        return if (activeOnly) contractorRepository.findByDeleted(false)
        else contractorRepository.findAll()
    }

    @Transactional
    fun upsert(contractor: Contractor): Contractor {
        return contractorRepository.save(contractor)
    }

    fun deactivate(id: Int) {
        contractorRepository.findById(id)
            .map { contractorRepository.save(it.copy(deleted = true)) }
            .orElseThrow { DriverException("Kontrahent o id $id nie istnieje") }
    }
}