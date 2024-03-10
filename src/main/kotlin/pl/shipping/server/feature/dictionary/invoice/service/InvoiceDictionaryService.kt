package pl.shipping.server.feature.dictionary.invoice.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.dictionary.invoice.model.CostInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.model.SalesInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.repository.CostInvoiceDictionaryRepository
import pl.shipping.server.feature.dictionary.invoice.repository.SalesInvoiceDictionaryRepository

@Service
class InvoiceDictionaryService(
    private val costRepository: CostInvoiceDictionaryRepository,
    private val salesRepository: SalesInvoiceDictionaryRepository
) {
    fun getSales(): List<SalesInvoiceDictionary> {
        return salesRepository.findAll()
    }

    fun upsertSales(salesInvoiceDictionary: SalesInvoiceDictionary): SalesInvoiceDictionary {
        return salesRepository.save(salesInvoiceDictionary)
    }

    fun deleteSales(id: Int) {
        salesRepository.deleteById(id)
    }

    fun getCosts(): List<CostInvoiceDictionary> {
        return costRepository.findAll()
    }

    fun upsertCosts(salesInvoiceDictionary: CostInvoiceDictionary): CostInvoiceDictionary {
        return costRepository.save(salesInvoiceDictionary)
    }

    fun deleteCosts(id: Int) {
        costRepository.deleteById(id)
    }
}
