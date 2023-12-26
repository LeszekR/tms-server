package pl.shipping.server.feature.user.external.driver.controller

import org.assertj.core.api.Assertions.assertThat
import org.assertj.core.api.Assertions.assertThatThrownBy
import org.hamcrest.Matchers.hasSize
import org.hamcrest.Matchers.`is`
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.data.repository.findByIdOrNull
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import pl.shipping.server.IntegrationTest
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.feature.user.driver.model.Driver
import pl.shipping.server.feature.user.driver.repository.DriverRepository

internal class DriverControllerTest : IntegrationTest() {

    @Autowired
    lateinit var driverRepository: DriverRepository

    @Test
    fun `should get only active drivers`() {
        //given
        val expectedNumberOfDrivers = driverRepository.findByDeleted(false).size
        assertThat(expectedNumberOfDrivers).isGreaterThan(0)

        //when, then
        apiHelper.getRequest("/drivers", RolesDefinition.Employee)
            .andExpect(jsonPath("$", hasSize<Int>(expectedNumberOfDrivers)))
    }

    @Test
    fun `should get all drivers`() {
        //given
        val expectedNumberOfDrivers = driverRepository.findAll().size
        assertThat(expectedNumberOfDrivers).isGreaterThan(0)

        //when, then
        apiHelper.getRequest("/drivers?activeOnly=false", RolesDefinition.Employee)
            .andExpect(jsonPath("$", hasSize<Int>(expectedNumberOfDrivers)))
    }

    @Test
    fun `should create new driver`() {
        //given
        val numberOfExistingDrivers = driverRepository.count()

        val driverToSave = Driver(firstName = "imie", lastName = "nazwisko", document = "doc", drivingLicence = "prwoJazdy")

        //when, then
        apiHelper.postRequest("/drivers", driverToSave, RolesDefinition.Employee)
            .andExpect(status().isOk)
            .andExpect(jsonPath("\$.id").exists())
            .andExpect(jsonPath("\$.firstName", `is`(driverToSave.firstName)))
            .andExpect(jsonPath("\$.lastName", `is`(driverToSave.lastName)))
            .andExpect(jsonPath("\$.document", `is`(driverToSave.document)))
            .andExpect(jsonPath("\$.drivingLicence", `is`(driverToSave.drivingLicence)))

        assertThat(driverRepository.count()).isEqualTo(numberOfExistingDrivers + 1)
    }

    @Test
    fun `should update`() {
        //given
        val numberOfExistingDrivers = driverRepository.count()

        val originalData = driverRepository.findByDeleted(false)[0]
        val dataForUpdate = originalData.copy(firstName = "new name")

        //when
        apiHelper.postRequest("/drivers", dataForUpdate, RolesDefinition.Employee)
            .andExpect(status().isOk)
            .andExpect(jsonPath("\$.firstName", `is`(dataForUpdate.firstName))) //this changed
            .andExpect(jsonPath("\$.id", `is`(originalData.id)))
            .andExpect(jsonPath("\$.lastName", `is`(originalData.lastName)))
            .andExpect(jsonPath("\$.document", `is`(originalData.document)))
            .andExpect(jsonPath("\$.drivingLicence", `is`(originalData.drivingLicence)))

        //then
        assertThat(driverRepository.count()).isEqualTo(numberOfExistingDrivers)
        assertThat(driverRepository.findByIdOrNull(originalData.id)!!)
            .extracting(Driver::firstName).isEqualTo(dataForUpdate.firstName)
    }

    @Test
    fun `should deactivate`() {
        //given
        val numberOfExistingDrivers = driverRepository.count()

        val driverToDeactivate = driverRepository.findByDeleted(false)[0]

        //when
        apiHelper.deleteRequest("/drivers/${driverToDeactivate.id}", RolesDefinition.Employee)
            .andExpect(status().isOk)

        //then
        assertThat(driverRepository.count()).isEqualTo(numberOfExistingDrivers)
        assertThat(driverRepository.findByIdOrNull(driverToDeactivate.id)!!)
            .extracting(Driver::deleted).isEqualTo(true)
    }

    @Test
    fun `should throw exception while trying to deactivate non existing driver`() {
        //given
        val numberOfActiveDrivers = driverRepository.findByDeleted(false).size

        //when
        assertThatThrownBy { apiHelper.deleteRequest("/drivers/${Int.MAX_VALUE}", RolesDefinition.Employee) }
            .hasMessage("Request processing failed: pl.shipping.server.feature.user.driver.exception.DriverException: Kierowca o id 2147483647 nie istnieje")


        //then
        assertThat(driverRepository.findByDeleted(false).size).isEqualTo(numberOfActiveDrivers)
    }
}