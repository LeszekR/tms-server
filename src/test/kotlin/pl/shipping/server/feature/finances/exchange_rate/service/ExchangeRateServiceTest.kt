package pl.shipping.server.feature.finances.exchange_rate.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import java.math.BigDecimal
import java.time.LocalDate


class ExchangeRateServiceTest : IntegrationTest() {

    @Autowired
    lateinit var exchangeRateRepository: ExchangeRateRepository

    @Autowired
    lateinit var exchangeRateService: ExchangeRateService

    @AfterEach
    fun cleanupRates() {
        exchangeRateRepository.deleteAll()
    }

    /**
     * Not a fan of this test as it is hardcoded against real NBP api,
     * but I would recommend to keep it in the development phase as it gives 100% confidence that data works as expected.
     *
     * In the future I would recommend switching to Mockito and mocking the answers
     *
     * Taking data from below as reference:
     * https://api.nbp.pl/api/exchangerates/tables/c/2024-04-16
     * https://api.nbp.pl/api/exchangerates/tables/a/2024-04-15
     *
     * */
    @Test
    fun `should complete date for rows that are missing C data`() {
        //given
        val tradingDate =  LocalDate.parse("2024-04-15")
        val effectiveDate =  LocalDate.parse("2024-04-16")
        val someDummyDateThatShouldBeOverriddenByApiResponse = effectiveDate.plusDays(50)

        val incomplete = exchangeRateRepository.save(
            ExchangeRate(
                tradingDate = tradingDate,
                effectiveDate = someDummyDateThatShouldBeOverriddenByApiResponse,
                aNumber = "074/A/NBP/2024",
                aSekPln = BigDecimal.valueOf(0.3702),
                aEurPln = BigDecimal.valueOf(4.2851),
                aGbpPln = BigDecimal.valueOf(5.0192)
            )
        )

        assertThat(exchangeRateRepository.count()).isEqualTo(1L)

        //when
        exchangeRateService.performDataUpdate()

        //then
        val updated = exchangeRateRepository.findByIdOrNull(incomplete.tradingDate)!!

        assertThat(updated.effectiveDate).isEqualTo(effectiveDate)
        assertThat(updated.tradingDate).isEqualTo(tradingDate)

        assertThat(updated.aNumber).isEqualTo("074/A/NBP/2024")
        assertThat(updated.aEurPln).isEqualTo(BigDecimal.valueOf(4.2851))
        assertThat(updated.aGbpPln).isEqualTo(BigDecimal.valueOf(5.0192))
        assertThat(updated.aSekPln).isEqualTo(BigDecimal.valueOf(0.3702))

        assertThat(updated.cNumber).isEqualTo("075/C/NBP/2024")
        assertThat(updated.cEurPln).isEqualTo(BigDecimal.valueOf(4.2532))
        assertThat(updated.cGbpPln).isEqualTo(BigDecimal.valueOf(4.9862))
        assertThat(updated.cSekPln).isEqualTo(BigDecimal.valueOf(0.3677))

        assertThat(exchangeRateRepository.count()).isGreaterThan(1L)
    }
}