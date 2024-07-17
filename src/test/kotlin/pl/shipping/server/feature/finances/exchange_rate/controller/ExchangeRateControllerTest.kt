package pl.shipping.server.feature.finances.exchange_rate.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers
import org.hamcrest.Matchers.greaterThan
import org.hamcrest.Matchers.`is`
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.company.model.CompanyDetails
import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.repository.CompanyDetailsRepository
import pl.shipping.server.feature.finances.exchange_rate.NbpTestHelper
import pl.shipping.server.feature.finances.exchange_rate.dto.ExchangeRateSaveDto
import pl.shipping.server.feature.finances.exchange_rate.dto.MidAndBidDto
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee
import java.time.LocalDate
import java.util.stream.LongStream
import kotlin.random.Random

class ExchangeRateControllerTest : IntegrationTest() {

    val defaultCurrencies = listOf(Currency.SEK, Currency.GBP, Currency.EUR)

    val baseUrl = "/exchange-rates"

    lateinit var caller: Employee

    @Autowired
    lateinit var exchangeRateRepository: ExchangeRateRepository

    @Autowired
    lateinit var companyDetailsRepository: CompanyDetailsRepository

    @BeforeEach
    fun prepareData() {
        caller = databaseFixture.getEmployees().first()
        companyDetailsRepository.save(CompanyDetails(1, defaultCurrencies))
    }

    @AfterEach
    fun cleanupRates() {
        exchangeRateRepository.deleteAll()
        companyDetailsRepository.deleteAll()
    }

    @Test
    fun `should get list of rates`() {
        //given
        val ratesInDb = prepareRates(5)

        //when
        apiHelper.getRequest(path = baseUrl, employee = caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(ratesInDb.size)))
    }

    @Test
    fun `should perform on demand rate refresh`() {
        //given
        exchangeRateRepository.saveAll(
            NbpTestHelper.prepareCompleteRates(
                LocalDate.now().minusDays(5L),
                3.0,
                defaultCurrencies
            )
        )

        //when, then
        apiHelper.postRequest("${baseUrl}/refresh", null, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.length()", greaterThan(1)))

        assertThat(exchangeRateRepository.count()).isGreaterThan(1L)
    }

    fun prepareRates(daysBack: Long): List<ExchangeRate> {
        val value = 1.0

        return LongStream.rangeClosed(0, daysBack)
            .mapToObj { shift ->
                val date = LocalDate.now().minusDays(shift)
                val raw =
                    NbpTestHelper.prepareCompleteRate(effectiveDate = date, value = value, currency = Currency.EUR)
                exchangeRateRepository.save(raw)
            }.toList()
    }

    @Test
    fun `should not allow to save if not all currencies are provided`() {
        //given

        val dto = prepareInsertDto(listOf(Currency.SEK))

        //when, then
        apiHelper.postRequest(path = baseUrl, employee = caller, requestBody = dto)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)
            .andExpect(MockMvcResultMatchers.jsonPath("$.expectedCurrencies", `is`("SEK, GBP, EUR")))
    }

    @Test
    fun `should not allow to save if dates are duplicating`() {
        //given
        val ratesInDb = prepareRates(5)
        val dto = prepareInsertDto(date = ratesInDb[1].tradingDate)

        //when, then
        apiHelper.postRequest(path = baseUrl, employee = caller, requestBody = dto)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)
            .andExpect(MockMvcResultMatchers.jsonPath("$.dates", `is`("datesAlreadyTaken")))
    }

    @Test
    fun `should insert new rates`() {
        //given
        val initialCount = exchangeRateRepository.count()
        val dto = prepareInsertDto()

        //when
        apiHelper.postRequest(path = baseUrl, employee = caller, requestBody = dto)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        assertThat(exchangeRateRepository.count()).isEqualTo(initialCount + defaultCurrencies.size)

        val ratesForDate = exchangeRateRepository.findAllByTradingDateIn(listOf(dto.tradingDate))

        ratesForDate.forEach {
            assertThat(dto.rates[it.currency]?.bid).isEqualTo(it.bid)
            assertThat(dto.rates[it.currency]?.mid).isEqualTo(it.mid)
        }
    }

    private fun prepareInsertDto(
        currencies: List<Currency> = defaultCurrencies,
        date: LocalDate = LocalDate.now()
    ): ExchangeRateSaveDto {
        val midAndBid = currencies.associateWith { MidAndBidDto(Random.nextDouble(), Random.nextDouble()) }

        return ExchangeRateSaveDto(
            bidCode = "SomeCode",
            midCode = "SomeCodeToo",
            effectiveDate = date,
            tradingDate = date,
            rates = midAndBid
        )
    }
}