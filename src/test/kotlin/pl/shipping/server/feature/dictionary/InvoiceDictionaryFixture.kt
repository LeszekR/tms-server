package pl.shipping.server.feature.dictionary

import org.springframework.stereotype.Component
import pl.shipping.server.feature.dictionary.invoice.model.CostInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.model.SalesInvoiceDictionary
import pl.shipping.server.feature.dictionary.invoice.repository.CostInvoiceDictionaryRepository
import pl.shipping.server.feature.dictionary.invoice.repository.SalesInvoiceDictionaryRepository

@Component
class InvoiceDictionaryFixture(
    private var costRepository: CostInvoiceDictionaryRepository,
    private var salesRepository: SalesInvoiceDictionaryRepository,
) {

    fun prepareCostDictionary(): CostInvoiceDictionary {
        return costRepository.save(
            CostInvoiceDictionary(
                dictionaryText = DictionaryTextFixture.createText(),
                accountAssign = "assigned"
            )
        )
    }

    fun prepareSalesDictionary(): SalesInvoiceDictionary {
        return salesRepository.save(
            SalesInvoiceDictionary(
                dictionaryText = DictionaryTextFixture.createText(),
                accountAssign = "assigned"
            )
        )
    }
}