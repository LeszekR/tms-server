package pl.shipping.server.feature.vat.api

import eu.viesapi.client.VIESAPIClient
import eu.viesapi.client.VIESData
import org.slf4j.LoggerFactory
import org.springframework.beans.factory.annotation.Value
import org.springframework.stereotype.Service
import org.springframework.web.reactive.function.client.WebClient
import pl.shipping.server.feature.vat.dto.vatinfo.TraderAddressDto
import pl.shipping.server.feature.vat.dto.vatinfo.ViesResponseDto
import pl.shipping.server.feature.vat.dto.whitelist.SearchApiResponse
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import pl.shipping.server.feature.vat.exception.NonExistentEntityException
import pl.shipping.server.feature.vat.model.BusinessEntity
import java.time.LocalDate

@Service
class VatInfoApi(
    @Value("\${api.whitelist.url}")
    private val whitelistUrl: String,
    @Value("\${api.whitelist.queryMaxSize}")
    private val whitelistUrlQueryMaxSize: Int,
    private val webClient: WebClient,
    private val viesApiClient: VIESAPIClient
) {
    companion object {
        private val log = LoggerFactory.getLogger(this::class.java)
    }

    //todo consider non-blocking api
    fun callWhitelistApi(inputs: List<BusinessEntity>): List<UserSearchResult> {
        return inputs
            .map { it.getVatId() }
            .chunked(whitelistUrlQueryMaxSize) { chunk -> chunk.joinToString(separator = ",") }
            .parallelStream()
            .map { pathParam ->
                webClient.get()
                    .uri("${whitelistUrl}${pathParam}?date=${LocalDate.now()}")
                    .retrieve()
                    .bodyToMono(SearchApiResponse::class.java)
                    .block()
            }
            .flatMap { response -> response?.result?.entries?.stream() }
            .toList()
    }

    fun callVies(businessEntity: BusinessEntity): ViesResponseDto? {
        val viesData = getViesData(businessEntity)
        if (viesData != null) {
            return ViesResponseDto(
                viesData!!.uid,
                viesData.countryCode,
                viesData.vatNumber,
                viesData.isValid,
                viesData.traderName,
                viesData.traderCompanyType,
                parseAddress(viesData.traderAddress),
                viesData.id,
                viesData.date,
                viesData.source
            )
        }else{
            return null
        }
    }

    private fun parseAddress(address: String): TraderAddressDto {
        val lines = address.split("\n")
        val postalCode = lines[2].trim().substring(0, 6).trim()
        return TraderAddressDto(lines[0].trim(), lines[1].trim(), postalCode)
    }

    private fun getViesData(businessEntity: BusinessEntity): VIESData? {
        try {
            return viesApiClient.getVIESData("${businessEntity.getCountryCode()}${businessEntity.getVatId()}")
        } catch (e: Exception) {
            log.error(e.message)
            return null;
        }
    }
}
