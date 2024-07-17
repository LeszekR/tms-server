package pl.shipping.server.feature.finances.exchange_rate.service

import org.slf4j.Logger
import org.slf4j.LoggerFactory
import org.springframework.scheduling.annotation.Scheduled
import org.springframework.stereotype.Service
import pl.shipping.server.config.exception.throwables.ValidationException
import pl.shipping.server.feature.company.service.CompanyDetailsService
import pl.shipping.server.feature.finances.exchange_rate.api.ExchangeRateApiFactory
import pl.shipping.server.feature.finances.exchange_rate.dto.ExchangeRateSaveDto
import pl.shipping.server.feature.finances.exchange_rate.model.ExchangeRate
import pl.shipping.server.feature.finances.exchange_rate.repository.ExchangeRateRepository
import java.time.LocalDate

@Service
class ExchangeRateService(
    private val repository: ExchangeRateRepository,
    private val apiFactory: ExchangeRateApiFactory,
    private val companyDetailsService: CompanyDetailsService
) {

    companion object {
        val logger: Logger = LoggerFactory.getLogger(ExchangeRateService::class.java)
    }

    @Scheduled(cron = "\${api.exchange-rate.schedule}")
    fun getNewDataFromSourceApi(): List<ExchangeRate> {
        logger.info("Running exchange rate update")
        val companyDetails = companyDetailsService.getDetails() ?: run {
            logger.warn("Company details not set yet. Quitting")
            return listOf()
        }

        val incompleteRates = repository.findByBidCodeIsNullOrderByEffectiveDate()

        val rangeStart = determineRangeStart(incompleteRates)
        val rangeEnd = LocalDate.now()

        val collectedValues = apiFactory.getExchangeRateApi(companyDetails.getCountry())
            .getRates(rangeStart, rangeEnd, companyDetails.foreignCurrenciesUsed)

        if (incompleteRates.isEmpty()) {
            return repository.saveAll(collectedValues)
        }

        val mergedData = mergeNewDataWithExisting(incompleteRates, collectedValues)
        return repository.saveAll(mergedData)
    }

    private fun mergeNewDataWithExisting(
        incompleteRates: List<ExchangeRate>,
        collectedValues: List<ExchangeRate>
    ): List<ExchangeRate> {
        val incompleteMap = incompleteRates.associateBy { it.tradingDate to it.currency }
        return collectedValues.map {
            incompleteMap[it.tradingDate to it.currency]
                ?.copy(effectiveDate = it.effectiveDate, bid = it.bid, bidCode = it.bidCode)
                ?: it
        }
    }

    /**
     * 1. If DB is empty - grab all data from beginning of the year
     * 2. If there is an incomplete record - start from the oldest one
     * 3. Check for anything after last available record
     * */
    private fun determineRangeStart(incompleteRates: List<ExchangeRate>): LocalDate {
        incompleteRates.minOfOrNull { it.tradingDate }
            ?.let { return it }

        repository.findTopByOrderByEffectiveDateDesc()
            ?.let { return it.tradingDate }

        return LocalDate.of(LocalDate.now().year, 1, 1)
    }

    fun getList(from: LocalDate): List<ExchangeRate> {
        return repository.findByTradingDateAfterOrderByTradingDateDesc(from)
    }

    fun save(dto: ExchangeRateSaveDto) {
        val expectedCurrencies = companyDetailsService.getDetails()?.foreignCurrenciesUsed ?: listOf()

        val isAnyCurrencyMissing = !expectedCurrencies.all { it in dto.rates.keys }

        if (isAnyCurrencyMissing) {
            throw ValidationException(mapOf("expectedCurrencies" to expectedCurrencies.joinToString { it.name }))
        }

        if (repository.countByTradingDateOrEffectiveDate(dto.tradingDate, dto.effectiveDate) > 0) {
            throw ValidationException(mapOf("dates" to "datesAlreadyTaken"))
        }

        repository.saveAll(dto.toExchangeRates())
    }
}