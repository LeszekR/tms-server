package pl.shipping.server.feature.vat.controller

import com.fasterxml.jackson.databind.DeserializationFeature
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.vat.dto.BusinessEntityDto
import pl.shipping.server.feature.vat.dto.vatinfo.TraderAddressDto
import pl.shipping.server.feature.vat.dto.vatinfo.ViesResponseDto

class VatControllerTest : IntegrationTest() {
    val baseUrl = "/vat-info"

    lateinit var caller: Employee

    @BeforeEach
    fun prepareData() {
        caller = databaseFixture.getEmployees().first()
    }

    @Test
    fun `should check entity in vies`() {
        //given, when
        val businessEntity = BusinessEntityDto("00000000", "7272445205", "PL")
        val traderAddressDto = TraderAddressDto("WARSZAWA", "ZAGŁOBY 21 M10", "02-495")

        val result = apiHelper.postRequest("$baseUrl/vies", businessEntity, caller)
            .andExpect(MockMvcResultMatchers.status().isOk).andReturn()

        //then
        val vatResponse = deserializeViesResponse(result.response.contentAsString)
        val traderAddressStreet = vatResponse.traderAddress?.street?.let {
            String(
                it.toByteArray(Charsets.ISO_8859_1),
                Charsets.UTF_8
            )
        }

        assertThat(vatResponse.vatNumber).isEqualTo(businessEntity.getVatId())
        assertThat(traderAddressStreet).isEqualTo(traderAddressDto.street)
        assertThat(vatResponse.traderAddress?.postalCode).isEqualTo(traderAddressDto.postalCode)
        assertThat(vatResponse.traderAddress?.city).isEqualTo(traderAddressDto.city)
    }

    private fun deserializeViesResponse(input: String): ViesResponseDto{
        val objectMapper = jacksonObjectMapper()
        objectMapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false)
        return objectMapper.readValue(input, ViesResponseDto::class.java)
    }
}

