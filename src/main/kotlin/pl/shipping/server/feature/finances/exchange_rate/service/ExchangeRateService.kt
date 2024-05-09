package pl.shipping.server.feature.finances.exchange_rate.service

import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Service
import pl.shipping.server.config.exception.throwables.ValidationException
import pl.shipping.server.feature.finances.exchange_rate.api.ExchangeRateApi
import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpRateDto
import pl.shipping.server.feature.finances.exchange_rate.dto.api.NbpTableResultDto
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpCurrency
import pl.shipping.server.feature.finances.exchange_rate.dto.parameters.NbpTable
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import reactor.core.publisher.Mono
import java.math.BigDecimal
import java.time.LocalDate

@Service
class ExchangeRateService(
    private val exchangeRateRepository: ExchangeRateRepository,
    private val exchangeRateApi: ExchangeRateApi
) {

    companion object {
        val logger: Logger = LoggerFactory.getLogger(ExchangeRateService::class.java)
    }

    @Scheduled(cron = "\${nbp.schedule}")
    fun performDataUpdate(): List<ExchangeRate> {
        logger.info("Running NBP rates update")

        val rangeStart = determineRangeStart()
        val rangeEnd = LocalDate.now()

        val tableA = exchangeRateApi.getTableForRange(rangeStart, rangeEnd, NbpTable.A).collectList()
        val tableC = exchangeRateApi.getTableForRange(rangeStart, rangeEnd, NbpTable.C).collectList()

        return Mono.zip(tableA, tableC) { tableAData, tableCData -> mergeDataFromTwoNbpTables(tableAData, tableCData) }
            .blockOptional()
            .orElseGet { listOf() }
    }

    /**
     * 1. If DB is empty - grab all data from beginning of the year
     * 2. If there is an incomplete record (no C data) start from the oldest incomplete one
     * 3. Check for anything after last available record
     * */
    private fun determineRangeStart(): LocalDate {
        exchangeRateRepository.findTopBycNumberIsNullOrderByEffectiveDate()
            ?.let { return it.tradingDate }

        exchangeRateRepository.findTopByOrderByEffectiveDateDesc()
            ?.let { return it.tradingDate }

        return LocalDate.of(LocalDate.now().year, 1, 1)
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
        tableC: List<NbpTableResultDto>
    ): List<ExchangeRate> {
        val cTableMappedByTradingDate = tableC.associateBy { it.tradingDate }

        val merged = tableA.map { aData ->
            val cData = cTableMappedByTradingDate[aData.effectiveDate]

            val aRates = aData.getRequiredRates()
            val cRates = cData?.getRequiredRates()

            ExchangeRate(
                aNumber = aData.tableNumber,
                cNumber = cData?.tableNumber,
                tradingDate = aData.effectiveDate,
                effectiveDate = cData?.effectiveDate ?: aData.effectiveDate.plusDays(1L),
                aEurPln = extractValue(aRates, NbpCurrency.EUR, NbpTable.A),
                aGbpPln = extractValue(aRates, NbpCurrency.GBP, NbpTable.A),
                aSekPln = extractValue(aRates, NbpCurrency.SEK, NbpTable.A),
                cEurPln = cRates?.let { extractValue(cRates, NbpCurrency.EUR, NbpTable.C) },
                cGbpPln = cRates?.let { extractValue(cRates, NbpCurrency.GBP, NbpTable.C) },
                cSekPln = cRates?.let { extractValue(cRates, NbpCurrency.SEK, NbpTable.C) },
            )
        }

        return exchangeRateRepository.saveAll(merged).sortedByDescending { it.tradingDate }
    }

    private fun extractValue(
        mappedRates: Map<NbpCurrency, NbpRateDto>,
        currency: NbpCurrency,
        nbpTable: NbpTable
    ): BigDecimal {
        val rate = mappedRates[currency]!!
        val value = if (nbpTable == NbpTable.A) rate.mid!! else rate.bid!!
        return BigDecimal.valueOf(value)
    }

    fun getList(from: LocalDate): List<ExchangeRate> {
        return exchangeRateRepository.findByTradingDateAfterOrderByTradingDateDesc(from)
    }

    fun save(rate: ExchangeRate): ExchangeRate {
        checkForDuplicatedDates(rate)
        return exchangeRateRepository.save(rate)
    }

    private fun checkForDuplicatedDates(rate: ExchangeRate) {
        if (exchangeRateRepository.countByEffectiveDate(rate.effectiveDate) > 0) {
            throw ValidationException(mapOf("effectiveDate" to ValidationException.DUPLICATED_VALUE_MESSAGE_PL))
        }

        if (exchangeRateRepository.countByTradingDate(rate.tradingDate) > 0) {
            throw ValidationException(mapOf("tradingDate" to ValidationException.DUPLICATED_VALUE_MESSAGE_PL))
        }
    }

    fun update(rate: ExchangeRate): ExchangeRate {
        return exchangeRateRepository.save(rate)
    }
}