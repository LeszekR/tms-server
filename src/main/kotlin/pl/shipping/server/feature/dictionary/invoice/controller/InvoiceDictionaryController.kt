package pl.shipping.server.feature.dictionary.invoice.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.dictionary.DictionaryShared
import pl.shipping.server.feature.dictionary.invoice.model.CostInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.model.SalesInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.service.InvoiceDictionaryService

@RestController
@RequestMapping(DictionaryShared.ROOT_PATH + "/invoices")
class InvoiceDictionaryController(private val service: InvoiceDictionaryService) {

    @GetMapping(DictionaryShared.INVOICE_SALES_PATH)
    fun getSales(): List<SalesInvoiceDictionary> {
        return service.getSales()
    }

    @PostMapping(DictionaryShared.INVOICE_SALES_PATH)
    fun upsertSales(@RequestBody salesInvoiceDictionary: SalesInvoiceDictionary): SalesInvoiceDictionary {
        return service.upsertSales(salesInvoiceDictionary)
    }

    @DeleteMapping(DictionaryShared.INVOICE_SALES_PATH + "/{id}")
    fun deleteSales(@PathVariable id: Int) {
        service.deleteSales(id)
    }

    @GetMapping(DictionaryShared.INVOICE_COSTS_PATH)
    fun getCosts(): List<CostInvoiceDictionary> {
        return service.getCosts()
    }

    @PostMapping(DictionaryShared.INVOICE_COSTS_PATH)
    fun upsertCosts(@RequestBody costInvoiceDictionary: CostInvoiceDictionary): CostInvoiceDictionary {
        return service.upsertCosts(costInvoiceDictionary)
    }

    @DeleteMapping(DictionaryShared.INVOICE_COSTS_PATH + "/{id}")
    fun deleteCosts(@PathVariable id: Int) {
        service.deleteCosts(id)
    }
}