package pl.shipping.server.feature.finances.exchange_rate.api.impl.pl

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.extension.ExtendWith
import org.mockito.ArgumentMatchers.anyString
import org.mockito.Mock
import org.mockito.Mockito.times
import org.mockito.Mockito.verify
import org.mockito.junit.jupiter.MockitoExtension
import org.mockito.kotlin.argumentCaptor
import org.mockito.kotlin.whenever
import org.springframework.web.reactive.function.client.WebClient
import pl.shipping.server.feature.finances.exchange_rate.NbpTestHelper
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.service.NbpExchangeRateApi
import reactor.core.publisher.Flux
import reactor.test.StepVerifier
import java.time.LocalDate

@ExtendWith(MockitoExtension::class)
class NbpApiTest {

    @Mock
    lateinit var webClient: WebClient

    @Mock
    private lateinit var requestHeadersUriSpecMock: WebClient.RequestHeadersUriSpec<*>

    @Mock
    private lateinit var requestHeadersSpecMock: WebClient.RequestHeadersSpec<*>

    @Mock
    private lateinit var responseSpecMock: WebClient.ResponseSpec

    @BeforeEach
    fun prepareMocks() {
        whenever(webClient.get()).thenReturn(requestHeadersUriSpecMock)
        whenever(requestHeadersUriSpecMock.uri(anyString())).thenReturn(requestHeadersSpecMock)
        whenever(requestHeadersSpecMock.retrieve()).thenReturn(responseSpecMock)
        whenever(responseSpecMock.bodyToFlux(NbpTableResultDto::class.java)).thenReturn(Flux.just(NbpTestHelper.prepareApiResponse()))
    }

    @Test
    fun `should call webClient once when date range is less or equal to MAX_API_DAY_RANGE`() {
        //given
        val api = NbpExchangeRateApi("http://api.nbp.pl", webClient)

        val until = LocalDate.now()
        val from = until.minusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE)

        //when
        val result = api.getTableForRange(from, until, NbpTable.A)

        //then
        StepVerifier.create(result)
            .expectNextCount(1)
            .verifyComplete()

        verify(webClient).get()
        verify(requestHeadersUriSpecMock).uri("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${from}/${until}/")
    }

    @Test
    fun `should call webClient twice when date range is over the MAX_API_DAY_RANGE`() {
        //given
        val api = NbpExchangeRateApi("http://api.nbp.pl", webClient)

        val until = LocalDate.now()
        val from = until.minusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE + 1)

        //when
        val result = api.getTableForRange(from, until, NbpTable.A)

        //then
        StepVerifier.create(result)
            .expectNextCount(2)
            .verifyComplete()

        verify(webClient, times(2)).get()

        val uriCaptor = argumentCaptor<String>()
        verify(requestHeadersUriSpecMock, times(2)).uri(uriCaptor.capture())
        val capturedUris = uriCaptor.allValues

        assertThat(capturedUris).hasSize(2)

        val firstRoundExpectedRangeStart = from
        val firstRoundExpectedRangeEnd = from.plusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE)
        assertThat(capturedUris[0]).isEqualTo("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${firstRoundExpectedRangeStart}/${firstRoundExpectedRangeEnd}/")

        val secondRoundExpectedRangeStart = firstRoundExpectedRangeEnd.plusDays(1)
        val secondRoundExpectedRangeEnd = until
        assertThat(capturedUris[1]).isEqualTo("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${secondRoundExpectedRangeStart}/${secondRoundExpectedRangeEnd}/")
    }

    @Test
    fun `should call webClient three times if total number of days in range is MAX_API_DAY_RANGE + MAX_API_DAY_RANGE + 23`() {
        //given
        val api = NbpExchangeRateApi("http://api.nbp.pl", webClient)

        val batchModulo = 23L
        val until = LocalDate.now()
        val from = until.minusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE * 2 + batchModulo)

        //when
        val result = api.getTableForRange(from, until, NbpTable.A)

        //then
        StepVerifier.create(result)
            .expectNextCount(3)
            .verifyComplete()

        verify(webClient, times(3)).get()

        val uriCaptor = argumentCaptor<String>()
        verify(requestHeadersUriSpecMock, times(3)).uri(uriCaptor.capture())
        val capturedUris = uriCaptor.allValues

        assertThat(capturedUris).hasSize(3)

        val firstRoundExpectedRangeStart = from
        val firstRoundExpectedRangeEnd = from.plusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE)
        assertThat(capturedUris[0]).isEqualTo("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${firstRoundExpectedRangeStart}/${firstRoundExpectedRangeEnd}/")

        val secondRoundExpectedRangeStart = firstRoundExpectedRangeEnd.plusDays(1)
        val secondRoundExpectedRangeEnd = secondRoundExpectedRangeStart.plusDays(NbpExchangeRateApi.MAX_API_DAY_RANGE)
        assertThat(capturedUris[1]).isEqualTo("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${secondRoundExpectedRangeStart}/${secondRoundExpectedRangeEnd}/")

        val thirdRoundExpectedRangeStart = secondRoundExpectedRangeEnd.plusDays(1)
        val thirdRoundExpectedRangeEnd = until
        assertThat(capturedUris[2]).isEqualTo("http://api.nbp.pl/exchangerates/tables/${NbpTable.A}/${thirdRoundExpectedRangeStart}/${thirdRoundExpectedRangeEnd}/")
    }
}