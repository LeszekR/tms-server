package pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.service

import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.stereotype.Service
import org.springframework.web.reactive.function.client.WebClient
import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.model.SupportedCountry
import pl.shipping.server.feature.finances.exchange_rate.api.ExchangeRateApi
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.api.impl.pl.dto.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import reactor.core.publisher.Flux
import reactor.core.publisher.Mono
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/**
 *  API docs: https://api.nbp.pl/en.html#kursyFull
 *
 *  MID -> from table A
 *  BID -> from table C.
 *
 *  IMPORTANT NOTE:
 *  Bid data is always one working day after mid.
 * */
@Service
class NbpExchangeRateApi(
    @Value("\${api.exchange-rate.nbp.url}")
    private val baseUrl: String,
    private val webClient: WebClient
) : ExchangeRateApi {

    companion object {
        private val log = LoggerFactory.getLogger(this::class.java)
        const val MAX_API_DAY_RANGE: Long = 50
    }

    override fun getOriginCountry(): SupportedCountry {
        return SupportedCountry.PL
    }

    override fun getRates(
        rangeStart: LocalDate,
        rangeEnd: LocalDate,
        scopedCurrencies: List<Currency>
    ): List<ExchangeRate> {
        val scopedCurrenciesStringValues = scopedCurrencies.map { it.name }.toSet()

        val mid = getDesiredCurrencies(rangeStart, rangeEnd, scopedCurrenciesStringValues, NbpTable.A)
        val bid = getDesiredCurrencies(rangeStart, rangeEnd, scopedCurrenciesStringValues, NbpTable.C)

        return Mono.zip(mid, bid) { tableAData, tableCData -> mergeDataFromTwoNbpTables(tableAData, tableCData) }
            .blockOptional()
            .orElseGet { listOf() }
    }

    private fun getDesiredCurrencies(
        rangeStart: LocalDate,
        rangeEnd: LocalDate,
        scopedCurrenciesStringValues: Set<String>,
        table: NbpTable
    ): Mono<List<NbpTableResultDto>> {
        return getTableForRange(rangeStart, rangeEnd, table)
            .map { nb -> removeUnwantedCurrencies(nb, scopedCurrenciesStringValues) }
            .collectList()
    }

    fun getTableForRange(rangeStart: LocalDate, rangeEnd: LocalDate, table: NbpTable): Flux<NbpTableResultDto> {
        if (ChronoUnit.DAYS.between(rangeStart, rangeEnd) <= MAX_API_DAY_RANGE) {
            return callApi(rangeStart, rangeEnd, table)
        }

        val results = mutableListOf<Flux<NbpTableResultDto>>()

        var batchStartDate = rangeStart
        while (batchStartDate <= rangeEnd) {

            val batchEndDate = batchStartDate.plusDays(MAX_API_DAY_RANGE)
            if (batchEndDate >= rangeEnd) {
                results.add(callApi(batchStartDate, rangeEnd, table))
                break
            } else {
                results.add(callApi(batchStartDate, batchEndDate, table))
                batchStartDate = batchEndDate.plusDays(1)
            }
        }
        return Flux.concat(results)
    }

    private fun callApi(from: LocalDate, until: LocalDate, table: NbpTable): Flux<NbpTableResultDto> {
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

    /**
     * This is the most confusing part....
     * A table consists only of field called `effective date` which we treat as `trading date`
     *   So:
     *   "our" tradingDate  ===>  Table A effectiveDate
     *   "our" effectiveDate  ===>  Table C effectiveDate
     * */
    private fun mergeDataFromTwoNbpTables(
        tableA: List<NbpTableResultDto>,
        tableC: List<NbpTableResultDto>,
    ): List<ExchangeRate> {
        val cTableMappedByTradingDate = tableC.associateBy { it.tradingDate }

        return tableA.flatMap { aData ->
            val cData = cTableMappedByTradingDate[aData.effectiveDate]
            mergeRatesByTradingDate(aData, cData)
        }
    }

    private fun mergeRatesByTradingDate(tableA: NbpTableResultDto, tableC: NbpTableResultDto?): List<ExchangeRate> {
        val cRatesMappedByCurrency = tableC?.rates?.associateBy { it.currency }

        val base = ExchangeRate.Builder()
            .tradingDate(tableA.effectiveDate)
            .effectiveDate(tableC?.effectiveDate ?: tableA.effectiveDate.plusDays(1L))
            .midCode(tableA.tableNumber)
            .bidCode(tableC?.tableNumber)

        return tableA.rates.map {
            val bidForIteratedCurrency = cRatesMappedByCurrency?.get(it.currency)

            base
                .currency(Currency.valueOf(it.currency))
                .mid(it.mid!!)
                .bid(bidForIteratedCurrency?.bid)
                .build()
        }
    }

    fun removeUnwantedCurrencies(rates: NbpTableResultDto, scopedCurrencies: Set<String>): NbpTableResultDto {
        val filteredRates = rates.rates.filter { scopedCurrencies.contains(it.currency) }
        return rates.copy(rates = filteredRates)
    }
}