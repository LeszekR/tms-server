package pl.shipping.server.feature.finances.exchange_rate.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.ExtendWith
import org.mockito.ArgumentCaptor
import org.mockito.Captor
import org.mockito.InjectMocks
import org.mockito.Mock
import org.mockito.Mockito.verify
import org.mockito.Mockito.`when`
import org.mockito.junit.jupiter.MockitoExtension
import pl.shipping.server.feature.finances.exchange_rate.api.ExchangeRateApi
import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpRateDto
import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpCurrency
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import reactor.core.publisher.Flux
import java.math.BigDecimal
import java.time.LocalDate


@ExtendWith(MockitoExtension::class)
class ExchangeRateServiceUnitTest {

    @Captor
    lateinit var captor: ArgumentCaptor<List<ExchangeRate>>

    @Mock
    lateinit var exchangeRateApi: ExchangeRateApi

    @Mock
    lateinit var exchangeRateRepository: ExchangeRateRepository

    @InjectMocks
    lateinit var exchangeRateService: ExchangeRateService


    @Test
    fun `should not break if there is no matching C data published yet and keep only the data from table A`() {
        //given
        val today = LocalDate.now()
        val tradingDate = LocalDate.parse("2024-04-15")
        val effectiveDate = LocalDate.parse("2024-04-16")

        val mockDbEntry = prepareData(tradingDate, effectiveDate)

        `when`(exchangeRateRepository.findTopBycNumberIsNullOrderByEffectiveDate())
            .thenReturn(mockDbEntry)

        `when`(exchangeRateApi.getTableForRange(mockDbEntry.tradingDate, today, NbpTable.A))
            .thenReturn(Flux.fromIterable(mockATableApiResponse(tradingDate)))

        `when`(exchangeRateApi.getTableForRange(mockDbEntry.tradingDate, today, NbpTable.C))
            .thenReturn(Flux.empty())

        //when
        exchangeRateService.performDataUpdate()

        //then
        verify(exchangeRateRepository).saveAll(captor.capture())
        val capturedList = captor.value
        assertThat(capturedList).hasSize(1)

        val storedItem = capturedList[0]
        assertThat(storedItem.effectiveDate).isEqualTo(mockDbEntry.effectiveDate)
        assertThat(storedItem.tradingDate).isEqualTo(mockDbEntry.tradingDate)


        assertThat(storedItem.aNumber).isEqualTo(mockDbEntry.aNumber)
        assertThat(storedItem.aEurPln).isEqualTo(mockDbEntry.aEurPln)
        assertThat(storedItem.aGbpPln).isEqualTo(mockDbEntry.aGbpPln)
        assertThat(storedItem.aSekPln).isEqualTo(mockDbEntry.aSekPln)

        assertThat(storedItem.cNumber).isNull()
        assertThat(storedItem.cGbpPln).isNull()
        assertThat(storedItem.cSekPln).isNull()
        assertThat(storedItem.cEurPln).isNull()
    }

    private fun mockATableApiResponse(tradingDate: LocalDate): List<NbpTableResultDto> {
        return listOf(
            NbpTableResultDto(
                tableNumber = "074/A/NBP/2024",
                effectiveDate = tradingDate,
                rates = listOf(
                    NbpRateDto(NbpCurrency.SEK.name, 0.3702, 0.5),
                    NbpRateDto(NbpCurrency.EUR.name, 4.2851, 0.5),
                    NbpRateDto(NbpCurrency.GBP.name, 5.0192, 0.5),
                ),
                table = NbpTable.A
            )
        )
    }

    private fun prepareData(tradingDate: LocalDate, effectiveDate: LocalDate) = ExchangeRate(
        tradingDate = tradingDate,
        effectiveDate = effectiveDate,
        aNumber = "074/A/NBP/2024",
        aSekPln = BigDecimal.valueOf(0.3702),
        aEurPln = BigDecimal.valueOf(4.2851),
        aGbpPln = BigDecimal.valueOf(5.0192)
    )
}