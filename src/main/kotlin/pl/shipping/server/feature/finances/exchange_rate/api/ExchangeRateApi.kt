package pl.shipping.server.feature.finances.exchange_rate.api

import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.stereotype.Service
import org.springframework.web.reactive.function.client.WebClient
import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpTable
import reactor.core.publisher.Flux
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/**
 *  API docs: https://api.nbp.pl/en.html#kursyFull
 * */
@Service
class ExchangeRateApi(
    @Value("\${api.nbp.url}")
    private val baseUrl: String,
    private val webClient: WebClient
) {

    companion object {
        private val log = LoggerFactory.getLogger(this::class.java)
        const val MAX_API_DAY_RANGE: Long = 50
    }

    fun getTableForRange(from: LocalDate, until: LocalDate, table: NbpTable): Flux<NbpTableResultDto> {
        if (ChronoUnit.DAYS.between(from, until) <= MAX_API_DAY_RANGE) {
            return callForRange(from, until, table)
        }

        val results = mutableListOf<Flux<NbpTableResultDto>>()

        var batchStartDate = from
        while (batchStartDate <= until) {

            val batchEndDate = batchStartDate.plusDays(MAX_API_DAY_RANGE)
            if (batchEndDate >= until) {
                results.add(callForRange(batchStartDate, until, table))
                break
            } else {
                results.add(callForRange(batchStartDate, batchEndDate, table))
                batchStartDate = batchEndDate.plusDays(1)
            }
        }
        return Flux.concat(results)
    }

    private fun callForRange(from: LocalDate, until: LocalDate, table: NbpTable): Flux<NbpTableResultDto> {
        val url = "${baseUrl}/exchangerates/tables/${table}/${from}/${until}/"
        return webClient.get()
            .uri(url)
            .retrieve()
            .bodyToFlux(NbpTableResultDto::class.java)
            .onErrorResume { e ->
                log.error("Error fetching data from NBP API: ${e.message}", e)
                Flux.empty()
            }
    }
}