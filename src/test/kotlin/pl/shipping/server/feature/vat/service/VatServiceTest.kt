package pl.shipping.server.feature.vat.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.vat.dto.whitelist.SearchApiResponse
import pl.shipping.server.feature.vat.dto.whitelist.SearchResult
import pl.shipping.server.feature.vat.dto.whitelist.Subject
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import pl.shipping.server.feature.vat.model.BusinessEntity
import java.time.LocalDate
import java.util.stream.IntStream

class VatServiceTest : IntegrationTest() {

    @Autowired
    lateinit var vatService: VatService

    val businessEntity = object : BusinessEntity {
        override fun getAccountNumber(): String {
            return "00000000"
        }

        override fun getVatId(): String {
            return "111111111"
        }
    }

    @Test
    fun `should mark entity as valid when api response is a match`() {
        val mockResponse = prepareMockResponse(
            mutableMapOf(businessEntity.getVatId() to listOf(businessEntity.getAccountNumber(), "another one"))
        )
        val expectedUrlCall = "/nips/${businessEntity.getVatId()}?date=${LocalDate.now()}"
        wireMockConfig.prepareGet(expectedUrlCall, mockResponse)


        val result = vatService.checkWhitelist(listOf(businessEntity))

        assertThat(result.get(businessEntity)).isTrue()
    }

    @Test
    fun `should mark entity as invalid when user is in response but not the account`() {
        val mockResponse = prepareMockResponse(
            mutableMapOf(businessEntity.getVatId() to listOf("a different account"))
        )
        val expectedUrlCall = "/nips/${businessEntity.getVatId()}?date=${LocalDate.now()}"
        wireMockConfig.prepareGet(expectedUrlCall, mockResponse)


        val result = vatService.checkWhitelist(listOf(businessEntity))

        assertThat(result.get(businessEntity)).isFalse()
    }


    private fun prepareMockResponse(vatToAccounts: Map<String, List<String>>): SearchApiResponse {
        val userSearchResults = vatToAccounts.map {
            UserSearchResult(identifier = it.key, subjects = listOf(Subject(accountNumbers = it.value)))
        }.toList()
        val searchResult = SearchResult(requestId = "randomId", entries = userSearchResults)
        return SearchApiResponse(searchResult)
    }

    @Test
    fun `should make each whitelist call with params not exceeding max configured`() {
        val mockResponse = prepareMockResponse(
            mutableMapOf(businessEntity.getVatId() to listOf(businessEntity.getAccountNumber(), "another one"))
        )

        val input = IntStream.rangeClosed(1, 11)
            .mapToObj { shift ->
                object : BusinessEntity {
                    override fun getAccountNumber(): String {
                        return shift.toString()
                    }

                    override fun getVatId(): String {
                        return shift.toString()
                    }
                }
            }.toList()
        wireMockConfig.prepareGet(response = mockResponse)

        vatService.checkWhitelist(input)


        val expectedFirstCall = "/nips/1,2,3,4,5?date=${LocalDate.now()}"
        val expectedSecondCall = "/nips/6,7,8,9,10?date=${LocalDate.now()}"
        val expectedThirdCall = "/nips/11?date=${LocalDate.now()}"
        wireMockConfig.verifyGetCalls(1, expectedFirstCall)
        wireMockConfig.verifyGetCalls(1, expectedSecondCall)
        wireMockConfig.verifyGetCalls(1, expectedThirdCall)
    }
}