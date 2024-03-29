package pl.shipping.server.config.jpa

import jakarta.persistence.AttributeConverter
import jakarta.persistence.Converter
import java.time.LocalDateTime

@Converter(autoApply = true)
class PostgresInfinityConverter : AttributeConverter<LocalDateTime, LocalDateTime> {
    companion object {
        val min: LocalDateTime = LocalDateTime.of(1900, 1, 1, 10, 0)
        val max: LocalDateTime = LocalDateTime.of(3000, 1, 1, 10, 0)

        private fun convertInfinityValues(source: LocalDateTime?): LocalDateTime? {
            return when {
                source == null -> null
                source.isBefore(min) -> min
                source.isAfter(max) -> max
                else -> source
            }
        }
    }

    override fun convertToDatabaseColumn(attribute: LocalDateTime?): LocalDateTime? {
        return convertInfinityValues(attribute)
    }

    override fun convertToEntityAttribute(dbData: LocalDateTime?): LocalDateTime? {
        return convertInfinityValues(dbData)
    }
}