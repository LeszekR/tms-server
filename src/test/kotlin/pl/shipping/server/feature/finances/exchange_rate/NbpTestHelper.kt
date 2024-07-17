package pl.shipping.server.feature.finances.exchange_rate

import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.utils.DatabaseFixture
import java.time.LocalDate

class NbpTestHelper {

    companion object {

        fun prepareCompleteRates(
            effectiveDate: LocalDate = LocalDate.now(),
            value: Double,
            currencies: List<Currency>
        ): List<ExchangeRate> {
            return currencies.map { prepareCompleteRate(effectiveDate = effectiveDate, value = value, currency = it) }
        }

        fun prepareCompleteRate(
            effectiveDate: LocalDate = LocalDate.now(),
            midCode: String = DatabaseFixture.faker.text().text(5),
            bidCode: String = DatabaseFixture.faker.text().text(5),
            value: Double,
            currency: Currency
        ): ExchangeRate {
            val tradingDate = effectiveDate.minusDays(1)
            return ExchangeRate(
                midCode = midCode,
                bidCode = bidCode,
                effectiveDate = effectiveDate,
                tradingDate = tradingDate,
                mid = value,
                bid = value,
                currency = currency
            )
        }

        fun prepareApiResponse(): NbpTableResultDto {
            return NbpTableResultDto(
                effectiveDate = LocalDate.now(),
                tradingDate = LocalDate.now(),
                rates = listOf(),
                tableNumber = "tableNum",
                table = NbpTable.C,
            )
        }
    }
}