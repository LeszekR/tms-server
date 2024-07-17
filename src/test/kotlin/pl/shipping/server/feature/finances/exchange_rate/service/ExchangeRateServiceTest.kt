package pl.shipping.server.feature.finances.exchange_rate.service

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.tuple
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.company.model.CompanyDetails
import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.repository.CompanyDetailsRepository
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import java.time.LocalDate


class ExchangeRateServiceTest : IntegrationTest() {

    @Autowired
    lateinit var exchangeRateRepository: ExchangeRateRepository

    @Autowired
    lateinit var companyDetailsRepository: CompanyDetailsRepository

    @Autowired
    lateinit var exchangeRateService: ExchangeRateService

    @AfterEach
    fun cleanupRates() {
        exchangeRateRepository.deleteAll()
        companyDetailsRepository.deleteAll()
    }

    /**
     * Not a fan of this test as it is hardcoded against real NBP api and after few years it will load a huge redundant amount of data.
     * I would recommend to keep it in the development phase as it gives 100% confidence that data works as expected but move to wiremock in the future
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
        companyDetailsRepository.save(CompanyDetails(1, listOf(Currency.SEK, Currency.GBP, Currency.EUR)))
        val tradingDate = LocalDate.parse("2024-04-15")
        val effectiveDate = LocalDate.parse("2024-04-16")

        val incomplete = exchangeRateRepository.saveAll(prepareIncompleteData(tradingDate, effectiveDate))

        assertThat(exchangeRateRepository.count()).isEqualTo(3L)

        //when
        exchangeRateService.getNewDataFromSourceApi()

        //then
        val ids = incomplete.map { it.id }
        val updated = exchangeRateRepository.findAllById(ids)

        assertThat(updated)
            .extracting("effectiveDate", "tradingDate", "midCode", "bidCode")
            .containsOnly(tuple(effectiveDate, tradingDate, "074/A/NBP/2024", "075/C/NBP/2024"))
        
        val byCurrency = updated.associateBy { it.currency }

        assertThat(byCurrency[Currency.EUR])
            .extracting("mid", "bid")
            .containsExactly(4.2851, 4.2532)

        assertThat(byCurrency[Currency.SEK])
            .extracting("mid", "bid")
            .containsExactly(0.3702, 0.3677)

        assertThat(byCurrency[Currency.GBP])
            .extracting("mid", "bid")
            .containsExactly(5.0192, 4.9862)

        val tradingDates = updated.map { it.tradingDate }
        val ratesForTradingDate = exchangeRateRepository.findAllByTradingDateIn(tradingDates)
        assertThat(ratesForTradingDate).hasSize(updated.size)
    }

    private fun prepareIncompleteData(tradingDate: LocalDate, effectiveDate: LocalDate): List<ExchangeRate> {
        val base = ExchangeRate.Builder()
            .tradingDate(tradingDate)
            .effectiveDate(effectiveDate)
            .midCode("074/A/NBP/2024")

        val sek = base.currency(Currency.SEK).mid(0.3702).build()
        val eur = base.currency(Currency.EUR).mid(4.2851).build()
        val gbp = base.currency(Currency.GBP).mid(5.0192).build()

        return listOf(sek, eur, gbp)
    }

    @Test
    fun `should not perform update if company details is not set`() {
        //given
        val initialDbCount = exchangeRateRepository.count()
        // when
        exchangeRateService.getNewDataFromSourceApi()
        //then
        assertThat(exchangeRateRepository.count()).isEqualTo(initialDbCount)
    }
}