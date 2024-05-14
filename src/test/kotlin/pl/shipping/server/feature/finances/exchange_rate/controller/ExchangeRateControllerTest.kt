package pl.shipping.server.feature.finances.exchange_rate.controller

import org.assertj.core.api.Assertions.assertThat
import org.hamcrest.Matchers
import org.hamcrest.Matchers.greaterThan
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.exception.throwables.ValidationException
import pl.shipping.server.feature.finances.exchange_rate.NbpTestHelper
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee
import java.math.BigDecimal
import java.time.LocalDate
import java.util.stream.LongStream

class ExchangeRateControllerTest : IntegrationTest() {

    val baseUrl = "/exchange-rates"

    lateinit var caller: Employee

    @Autowired
    lateinit var exchangeRateRepository: ExchangeRateRepository

    @BeforeEach
    fun prepareData() {
        caller = databaseFixture.getEmployees().first()
    }

    @AfterEach
    fun cleanupRates() {
        exchangeRateRepository.deleteAll()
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
        exchangeRateRepository.save(NbpTestHelper.prepareCompleteRate(LocalDate.now().minusDays(5L), BigDecimal.valueOf(3)))

        //when, then
        apiHelper.postRequest("${baseUrl}/refresh", null, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.length()", greaterThan(1)))

        assertThat(exchangeRateRepository.count()).isGreaterThan(1L)
    }

    @Test
    fun `should insert a new rate`() {
        //given
        val toInsert = NbpTestHelper.prepareCompleteRate(LocalDate.now(), BigDecimal.valueOf(3))

        //when, then
        apiHelper.postRequest(baseUrl, toInsert, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.aNumber", Matchers.`is`(toInsert.aNumber)))
            .andExpect(MockMvcResultMatchers.jsonPath("$.cNumber", Matchers.`is`(toInsert.cNumber)))
    }

    @Test
    fun `should trow exception when inserting new rate with duplicated tradingDate`() {
        //given
        val existing = exchangeRateRepository.save(NbpTestHelper.prepareCompleteRate(LocalDate.now(), BigDecimal.valueOf(3)))
        val toInsert = existing.copy(aNumber = "AAAA", cNumber = "CCCC", effectiveDate = LocalDate.now().plusDays(1))

        val initialDbCount = exchangeRateRepository.count()

        //when
        apiHelper.postRequest(baseUrl, toInsert, caller)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)
            .andExpect(MockMvcResultMatchers.jsonPath("$.tradingDate", Matchers.`is`(ValidationException.DUPLICATED_VALUE_MESSAGE_PL)))

        //then
        assertThat(exchangeRateRepository.count()).isEqualTo(initialDbCount)
    }

    @Test
    fun `should trow exception when inserting new rate with duplicated effectiveDate`() {
        //given
        val existing = exchangeRateRepository.save(NbpTestHelper.prepareCompleteRate(LocalDate.now(), BigDecimal.valueOf(3)))
        val toInsert = existing.copy(aNumber = "AAAA", cNumber = "CCCC", tradingDate = LocalDate.now().plusDays(1))

        val initialDbCount = exchangeRateRepository.count()

        //when
        apiHelper.postRequest(baseUrl, toInsert, caller)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)
            .andExpect(MockMvcResultMatchers.jsonPath("$.effectiveDate", Matchers.`is`(ValidationException.DUPLICATED_VALUE_MESSAGE_PL)))

        //then
        assertThat(exchangeRateRepository.count()).isEqualTo(initialDbCount)
    }

    fun prepareRates(daysBack: Long): List<ExchangeRate> {
        val value = BigDecimal(1)

        return LongStream.rangeClosed(0, daysBack)
            .mapToObj { shift ->
                val date = LocalDate.now().minusDays(shift)
                val raw = NbpTestHelper.prepareCompleteRate(date, value)
                exchangeRateRepository.save(raw)
            }.toList()
    }
}