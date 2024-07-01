package pl.shipping.server.feature.company.controller

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.EnumSource
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.company.dto.CompanyDetailsDto
import pl.shipping.server.feature.company.model.CompanyDetails
import pl.shipping.server.feature.company.model.Currency
import pl.shipping.server.feature.company.repository.CompanyDetailsRepository
import java.util.stream.Stream

class CompanyDetailsControllerTest : IntegrationTest() {

    val targetUrl = "/company-details"

    @Autowired
    lateinit var companyDetailsRepository: CompanyDetailsRepository

    @AfterEach
    fun clearData() {
        companyDetailsRepository.deleteAll()
    }

    @Test
    fun `should get company details`() {
        //given
        val expectedData = companyDetailsRepository.save(prepareModel())
        val employee = employeeRepository.findByUserPermission_Role(UserRole.szef).first()

        //when, then
        apiHelper.getRequest(targetUrl, employee)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(
                MockMvcResultMatchers.jsonPath("\$.contractor.id").value(expectedData.contractorId)
            )
    }

    @Test
    fun `should always replace company details with latest values and keep single row`() {
        //given
        val boss = employeeRepository.findByUserPermission_Role(UserRole.szef).first()

        val first = prepareDto(currencies = listOf(Currency.PLN))
        val second = prepareDto(currencies = listOf(Currency.SEK))
        val third = prepareDto(currencies = listOf(Currency.EUR))

        //when
        Stream.of(first, second, third)
            .forEach {
                apiHelper.postRequest(targetUrl, it, boss)
                    .andExpect(MockMvcResultMatchers.status().isOk)
            }

        //then
        val allDataInDb = companyDetailsRepository.findAll()
        assertThat(allDataInDb).hasSize(1)

        val result = allDataInDb.first()
        assertThat(result.contractorId).isEqualTo(third.contractor.id)
        assertThat(result.foreignCurrenciesUsed).containsExactlyInAnyOrder(Currency.EUR)
    }

    @ParameterizedTest
    @EnumSource(
        value = UserRole::class,
        names = ["szef"],
        mode = EnumSource.Mode.EXCLUDE
    )
    fun `should not allow to update values for non owner roles`(userRole: UserRole) {
        //given
        val unauthorizedEmployee = employeeRepository.findByUserPermission_Role(userRole).first()

        val requestBody = prepareDto()

        //when, then
        apiHelper.postRequest(targetUrl, requestBody, unauthorizedEmployee)
            .andExpect(MockMvcResultMatchers.status().isForbidden)
    }

    private fun prepareModel(currencies: List<Currency> = listOf(Currency.PLN)): CompanyDetails {
        val contractor = databaseFixture.insertContractors(1)[0]
        return CompanyDetails(contractor.id!!, currencies)
    }

    private fun prepareDto(currencies: List<Currency> = listOf(Currency.PLN)): CompanyDetailsDto {
        val contractor = databaseFixture.insertContractors(1)[0]
        return CompanyDetailsDto(currencies, contractor)
    }
}