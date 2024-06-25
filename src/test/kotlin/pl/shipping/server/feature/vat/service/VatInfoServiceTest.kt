package pl.shipping.server.feature.vat.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.Arguments
import org.junit.jupiter.params.provider.MethodSource
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.vat.dto.BusinessEntityDto
import pl.shipping.server.feature.vat.dto.vatinfo.TraderAddressDto
import pl.shipping.server.feature.vat.dto.whitelist.SearchApiResponse
import pl.shipping.server.feature.vat.dto.whitelist.SearchResult
import pl.shipping.server.feature.vat.dto.whitelist.Subject
import pl.shipping.server.feature.vat.dto.whitelist.UserSearchResult
import java.time.LocalDate
import java.util.stream.IntStream
import java.util.stream.Stream

class VatInfoServiceTest : IntegrationTest() {

    @Autowired
    lateinit var vatInfoService: VatInfoService

    val businessEntityDto = BusinessEntityDto("00000000", "7272445205", "PL")
    val nonExistentEntityDto = BusinessEntityDto("00000000", "7272445201", "PL")


    companion object {
        @JvmStatic
        fun provideSamplesForViesTesting(): Stream<Arguments> {
            return Stream.of(
                Arguments.of(
                    BusinessEntityDto("00000000", "7272445205", "PL"),
                    TraderAddressDto("WARSZAWA", "ZAGŁOBY 21 M10", "02-495")
                )
            )
        }
    }

    @ParameterizedTest
    @MethodSource("provideSamplesForViesTesting")
    fun `should test checking single business unit with NIP`(businessEntityDto: BusinessEntityDto, traderAddressDto: TraderAddressDto) {
        // given, when
        val result = vatInfoService.getDataFromVies(businessEntityDto)

        // then
        assertThat(result?.vatNumber).isEqualTo("7272445205")
        assertThat(result?.traderAddress).isEqualTo(traderAddressDto)
    }

    @Test
    fun `should throw nullpointer exception when checking nonexistent single business unit with NIP`() {
        // given, when, then
        assertThat(vatInfoService.getDataFromVies(nonExistentEntityDto)).isNull()
    }

    @Test
    fun `should mark entity as valid when api response is a match`() {
        //given
        val mockResponse = prepareMockResponse(
            mutableMapOf(
                businessEntityDto.getVatId() to listOf(
                    businessEntityDto.getAccountNumber(),
                    "another one"
                )
            )
        )
        val expectedUrlCall = "/nips/${businessEntityDto.getVatId()}?date=${LocalDate.now()}"
        wireMockConfig.prepareGet(expectedUrlCall, mockResponse)

        //when
        val result = vatInfoService.checkWhitelist(listOf(businessEntityDto))

        //then
        assertThat(result.get(businessEntityDto)).isTrue()
    }

    @Test
    fun `should mark entity as invalid when user is in response but not the account`() {
        //given
        val mockResponse = prepareMockResponse(
            mutableMapOf(businessEntityDto.getVatId() to listOf("a different account"))
        )
        val expectedUrlCall = "/nips/${businessEntityDto.getVatId()}?date=${LocalDate.now()}"
        wireMockConfig.prepareGet(expectedUrlCall, mockResponse)

        //when
        val result = vatInfoService.checkWhitelist(listOf(businessEntityDto))

        //then
        assertThat(result.get(businessEntityDto)).isFalse()
    }

    private fun prepareMockResponse(vatToAccounts: Map<String, List<String>>): SearchApiResponse {
        val userSearchResults = vatToAccounts.map {
            UserSearchResult(
                identifier = it.key,
                subjects = listOf(Subject(accountNumbers = it.value))
            )
        }.toList()
        val searchResult = SearchResult(requestId = "randomId", entries = userSearchResults)
        return SearchApiResponse(searchResult)
    }

    @Test
    fun `should make each whitelist call with params not exceeding max configured`() {
        //given
        val mockResponse = prepareMockResponse(
            mutableMapOf(
                businessEntityDto.getVatId() to listOf(
                    businessEntityDto.getAccountNumber(),
                    "another one"
                )
            )
        )

        val input = IntStream.rangeClosed(1, 11)
            .mapToObj { shift ->
                BusinessEntityDto("$shift", "$shift", "PL${businessEntityDto.getVatId()}")
            }.toList()
        wireMockConfig.prepareGet(response = mockResponse)

        //when
        vatInfoService.checkWhitelist(input)

        //then
        val expectedFirstCall = "/nips/1,2,3,4,5?date=${LocalDate.now()}"
        val expectedSecondCall = "/nips/6,7,8,9,10?date=${LocalDate.now()}"
        val expectedThirdCall = "/nips/11?date=${LocalDate.now()}"
        wireMockConfig.verifyGetCalls(1, expectedFirstCall)
        wireMockConfig.verifyGetCalls(1, expectedSecondCall)
        wireMockConfig.verifyGetCalls(1, expectedThirdCall)
    }
}
