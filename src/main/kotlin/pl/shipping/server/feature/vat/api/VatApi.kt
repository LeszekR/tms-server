package pl.shipping.server.feature.vat.api

import org.springframework.beans.factory.annotation.Value
import org.springframework.stereotype.Service
import org.springframework.web.reactive.function.client.WebClient
import pl.shipping.server.feature.vat.dto.whitelist.SearchApiResponse
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import pl.shipping.server.feature.vat.model.BusinessEntity
import java.time.LocalDate

@Service
class VatApi(
    @Value("\${api.whitelist.url}")
    private val whitelistUrl: String,
    @Value("\${api.whitelist.queryMaxSize}")
    private val whitelistUrlQueryMaxSize: Int,
    @Value("\${api.vies}")
    private val viesUrl: String,
    private val webClient: WebClient
) {

    fun checkVatId(vatId: String): Boolean {
        return true //todo #16 implement
    }

    //todo think about non-blocking api
    fun whiteListCheck(inputs: List<BusinessEntity>): List<UserSearchResult> {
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
}