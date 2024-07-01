package pl.shipping.server.feature.company.model

import jakarta.persistence.*

@Entity
@Table(name = "our_companies_details")
data class CompanyDetails(
    @Id
    val contractorId: Int,

    @Convert(converter = CurrencyListConverter::class)
    val foreignCurrenciesUsed: List<Currency>
) {

    @Converter
    class CurrencyListConverter : AttributeConverter<List<Currency>, String> {

        override fun convertToDatabaseColumn(attribute: List<Currency>): String {
            return attribute.joinToString(",") { it.name }
        }

        override fun convertToEntityAttribute(dbData: String?): List<Currency> {
            return dbData?.split(",")?.map { Currency.valueOf(it) } ?: emptyList()
        }
    }
}