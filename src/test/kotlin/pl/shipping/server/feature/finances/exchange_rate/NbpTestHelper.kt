package pl.shipping.server.feature.finances.exchange_rate

import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.utils.DatabaseFixture
import java.math.BigDecimal
import java.time.LocalDate

class NbpTestHelper {

    companion object {
        fun prepareCompleteRate(effectiveDate: LocalDate = LocalDate.now(), value: BigDecimal): ExchangeRate {
            val tradingDate = effectiveDate.minusDays(1)
            return ExchangeRate(
                aNumber = DatabaseFixture.faker.text().text(),
                cNumber = DatabaseFixture.faker.text().text(),
                effectiveDate = effectiveDate,
                tradingDate = tradingDate,
                aSekPln = value,
                cSekPln = value,
                aGbpPln = value,
                cGbpPln = value,
                aEurPln = value,
                cEurPln = value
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