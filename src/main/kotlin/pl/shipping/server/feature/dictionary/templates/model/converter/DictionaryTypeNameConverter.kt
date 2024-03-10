package pl.shipping.server.feature.dictionary.templates.model.converter

import jakarta.persistence.AttributeConverter
import jakarta.persistence.Converter
import pl.shipping.server.feature.dictionary.templates.model.types.DictionaryTypeName

@Converter(autoApply = true)
class DictionaryTypeNameConverter : AttributeConverter<DictionaryTypeName, String> {

    override fun convertToDatabaseColumn(attribute: DictionaryTypeName?): String? {
        return attribute?.value
    }

    override fun convertToEntityAttribute(dbData: String?): DictionaryTypeName? {
        return dbData?.let { DictionaryTypeName.fromValue(it) }
    }
}