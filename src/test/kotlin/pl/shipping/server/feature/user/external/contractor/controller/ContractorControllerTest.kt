package pl.shipping.server.feature.user.external.contractor.controller

import org.assertj.core.api.Assertions
import org.hamcrest.Matchers
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.feature.location.repository.CityToZipCodeRepository
import pl.shipping.server.feature.user.external.contractor.model.Address
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import pl.shipping.server.feature.user.external.contractor.repository.ContractorRepository
import java.time.LocalDateTime

internal class ContractorControllerTest : IntegrationTest() {

    @Autowired
    lateinit var contractorRepository: ContractorRepository

    @Autowired
    lateinit var cityToZipCodeRepository: CityToZipCodeRepository

    @Test
    fun `should get only active`() {
        //given
        val expectedNumberOfDrivers = contractorRepository.findByDeleted(false).size
        Assertions.assertThat(expectedNumberOfDrivers).isGreaterThan(0)

        val employee = employeeRepository.findByUserPermission_Role(UserRole.spedytor).first()

        //when, then
        apiHelper.getRequest("/contractors", employee)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(expectedNumberOfDrivers)))
    }

    @Test
    fun `should get all`() {
        //given
        val expectedNumberOfDrivers = contractorRepository.findAll().size
        Assertions.assertThat(expectedNumberOfDrivers).isGreaterThan(0)

        val employee = employeeRepository.findByUserPermission_Role(UserRole.spedytor).first()
        //when, then
        apiHelper.getRequest("/contractors?activeOnly=false", employee)
            .andExpect(MockMvcResultMatchers.jsonPath("$", Matchers.hasSize<Int>(expectedNumberOfDrivers)))
    }

    @Test
    fun `should create new`() {
        //given
        val exitingContractors = contractorRepository.count()
        val cityToZipCode = cityToZipCodeRepository.findAll()[0]

        val address = Address(
            name = "someName",
            zipCode2 = "100",
            building = "buildin",
            apartment = "aparmen",
            street = "street",
            cityToZipCode = cityToZipCode
        )
        val toSave = Contractor(
            deleted = false,
            lastUsed = LocalDateTime.now(),
            shortName = "shortName",
            language = "PL",
            markets = "PL",
            vatId = "PL000000000",
            contactAddress = address,
            office = address,
            symfName = "symfName",
            vatVerificationDate = LocalDateTime.now()
        )

        //when, then
        apiHelper.postRequest("/contractors", toSave, UserRole.spedytor)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id").exists())

        Assertions.assertThat(contractorRepository.count()).isEqualTo(exitingContractors + 1)
    }

    @Test
    fun `should update`() {
        //given
        val initialCount = contractorRepository.count()

        val originalData = contractorRepository.findByDeleted(false)[0]
        val dataForUpdate = originalData.copy(shortName = "new name")

        //when
        apiHelper.postRequest("/contractors", dataForUpdate, UserRole.spedytor)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(
                MockMvcResultMatchers.jsonPath(
                    "\$.shortName",
                    Matchers.`is`(dataForUpdate.shortName)
                )
            ) //this changed
            .andExpect(MockMvcResultMatchers.jsonPath("\$.id", Matchers.`is`(originalData.id)))

        //then
        Assertions.assertThat(contractorRepository.count()).isEqualTo(initialCount)
        Assertions.assertThat(contractorRepository.findByIdOrNull(originalData.id)!!)
            .extracting(Contractor::shortName).isEqualTo(dataForUpdate.shortName)
    }

    @Test
    fun `should deactivate`() {
        //given
        val initialCount = contractorRepository.count()

        val toDeactivate = contractorRepository.findByDeleted(false)[0]

        //when
        apiHelper.deleteRequest("/contractors/${toDeactivate.id}", UserRole.spedytor)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        Assertions.assertThat(contractorRepository.count()).isEqualTo(initialCount)
        Assertions.assertThat(contractorRepository.findByIdOrNull(toDeactivate.id)!!)
            .extracting(Contractor::deleted).isEqualTo(true)
    }

    @Test
    fun `should throw exception while trying to deactivate non existing`() {
        //given
        val initialCount = contractorRepository.findByDeleted(false).size

        //when
        apiHelper.deleteRequest("/contractors/${Int.MAX_VALUE}", UserRole.spedytor)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)

        //then
        Assertions.assertThat(contractorRepository.findByDeleted(false).size).isEqualTo(initialCount)
    }
}