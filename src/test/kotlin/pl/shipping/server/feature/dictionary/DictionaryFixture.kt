package pl.shipping.server.feature.dictionary

import jakarta.transaction.Transactional
import org.springframework.stereotype.Component
import pl.shipping.server.feature.dictionary.customer.model.CustomerShipmentDictionary
import pl.shipping.server.feature.dictionary.customer.repository.CustomerShipmentDictionaryRepository
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateFixed
import pl.shipping.server.feature.dictionary.templates.model.DictionaryTemplateVariable
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateFixedRepository
import pl.shipping.server.feature.dictionary.templates.repository.DictionaryTemplateVariableRepository
import pl.shipping.server.feature.dictionary.templates.repository.type.DictionaryGroupRepository
import pl.shipping.server.feature.dictionary.text.model.DictionaryText
import pl.shipping.server.feature.user.external.customer.model.Customer
import pl.shipping.server.utils.DatabaseFixture

@Component
class DictionaryFixture(
    private val fixedRepo: DictionaryTemplateFixedRepository,
    private val variableRepo: DictionaryTemplateVariableRepository,
    private val groupRepository: DictionaryGroupRepository,
    private val customerShipmentDictionaryRepository: CustomerShipmentDictionaryRepository
) {


    companion object {
        var textIndex = 0

        fun createText(): DictionaryText {
            textIndex ++
            val text = DictionaryText(
                textPl = DatabaseFixture.faker.text().text() + textIndex,
                textEn = DatabaseFixture.faker.text().text() + textIndex,
            )
            return text
        }
    }

    fun storeFixedInDb(): DictionaryTemplateFixed {
        return fixedRepo.save(prepareFixedRaw())
    }

    fun prepareFixedRaw(): DictionaryTemplateFixed {
        val group = groupRepository.findAll().first()
        val text = createText()
        return DictionaryTemplateFixed(group = group, dictionaryText = text)
    }

    @Transactional
    fun storeVariableInDb(customer: Customer): DictionaryTemplateVariable {
        return variableRepo.save(prepareVariable(customer))
    }

    fun prepareVariable(customer: Customer): DictionaryTemplateVariable {
        val group = groupRepository.findAll().first()
        val text = createText()

        return DictionaryTemplateVariable(
            dictionaryText = text,
            formPrintField = group,
            customerId = customer.id!!,
            formprintFieldIngredientId = 1)
    }

    @Transactional
    fun storeCustomerShipmentDictionaryInDb(customer: Customer): CustomerShipmentDictionary {
        val raw = prepareCustomerShipmentDictionary(customer)
        return customerShipmentDictionaryRepository.save(raw)
    }

    fun prepareCustomerShipmentDictionary(customer: Customer): CustomerShipmentDictionary {
        val text = createText()
        return CustomerShipmentDictionary(dictionaryText = text, customerId = customer.id!!, fieldIngredientId = 1)
    }
}