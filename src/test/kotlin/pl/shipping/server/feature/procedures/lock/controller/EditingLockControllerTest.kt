package pl.shipping.server.feature.procedures.lock.controller

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.ValueSource
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.test.web.servlet.result.MockMvcResultMatchers
import pl.shipping.server.IntegrationTest
import pl.shipping.server.feature.procedures.lock.dto.EditingLockRequestDto
import pl.shipping.server.feature.procedures.lock.model.EditingLock
import pl.shipping.server.feature.procedures.lock.repository.EditingLockRepository
import pl.shipping.server.feature.procedures.lock.service.EditingLockService
import pl.shipping.server.feature.user.external.driver.model.Driver
import pl.shipping.server.feature.user.external.driver.repository.DriverRepository
import java.time.LocalDateTime
import java.time.temporal.ChronoUnit

class EditingLockControllerTest : IntegrationTest() {

    @Autowired
    lateinit var lockRepository: EditingLockRepository

    @Autowired
    lateinit var driverRepository: DriverRepository

    @AfterEach
    fun cleanupAfterEachTest() {
        lockRepository.deleteAll()
    }

    @Test
    fun `should set lock for unlocked entity if no lock present`() {
        //given
        val caller = databaseFixture.getEmployees().first()
        val driver = driverRepository.findAll()[0]

        val request = EditingLockRequestDto(mapOf("driver" to driver.id!!))

        //when
        apiHelper.postRequest("/locks", request, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.lockEnd").exists())

        //then
        assertThat(lockRepository.findByUserName(caller.login))
            .hasSize(request.lockData.size)
    }

    @Test
    fun `should set lock for entity if other user lock is outdated`() {
        //given
        val driver = driverRepository.findAll()[0]

        val allEmployees = databaseFixture.getEmployees()
        val caller = allEmployees.first()

        val anotherUserThatLocks = allEmployees[1]
        val existingLock = createLockForDriverTable(driver, anotherUserThatLocks.login, lockEnd = LocalDateTime.now().minusSeconds(1L))

        val request = EditingLockRequestDto(mapOf("driver" to driver.id!!))

        //when
        apiHelper.postRequest("/locks", request, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.lockEnd").exists())

        //then
        assertThat(lockRepository.findByUserName(caller.login))
            .hasSize(request.lockData.size)
    }

    @ParameterizedTest
    @ValueSource(longs = [-5, -1, 0, 1, 5])
    fun `should prolong lock regardless of deadline`(timeShift: Long) {
        //given
        val caller = databaseFixture.getEmployees().first()
        val driver = driverRepository.findAll()[0]

        val time = LocalDateTime.now().plusMinutes(timeShift)
        createLockForDriverTable(driver, caller.login, time, time)

        val request = EditingLockRequestDto(mapOf("driver" to driver.id!!))

        //when
        apiHelper.postRequest("/locks", request, caller)
            .andExpect(MockMvcResultMatchers.status().isOk)
            .andExpect(MockMvcResultMatchers.jsonPath("$.lockEnd").exists())

        //then
        val userLock = lockRepository.findByUserName(caller.login)
        assertThat(userLock).hasSize(request.lockData.size)

        val expectedDeadline = LocalDateTime.now()
            .plusMinutes(EditingLockService.DEFAULT_LOCK_TIME)
            .truncatedTo(ChronoUnit.MINUTES)

        assertThat(userLock[0].lockEnd.truncatedTo(ChronoUnit.MINUTES)).isEqualTo(expectedDeadline)
    }

    @Test
    fun `should throw exception if entity is locked by someone else`() {
        //given
        val allDrivers = databaseFixture.getEmployees()
        val anotherUserThatLocks = allDrivers[1]

        val caller = allDrivers[0]
        val driver = driverRepository.findAll()[0]

        createLockForDriverTable(driver, anotherUserThatLocks.login)

        val request = EditingLockRequestDto(mapOf("driver" to driver.id!!))

        //when, then
        apiHelper.postRequest("/locks", request, caller)
            .andExpect(MockMvcResultMatchers.status().isBadRequest)
    }

    @Test
    fun `should release user lock`() {
        //given
        val allDrivers = databaseFixture.getEmployees()
        val caller = allDrivers[0]
        val anotherUserThatLocks = allDrivers[1]

        val driver = driverRepository.findAll()[0]
        val existingLockCaller = createLockForDriverTable(driver, caller.login, LocalDateTime.now().plusMinutes(1L))
        val existingLockAnotherUser = createLockForDriverTable(driver, anotherUserThatLocks.login, LocalDateTime.now().plusMinutes(1L))


        //when
        apiHelper.deleteRequest("/locks", caller)
            .andExpect(MockMvcResultMatchers.status().isOk)

        //then
        val resultingLock = lockRepository.findAll()
        assertThat(resultingLock)
            .extracting("userName")
            .containsOnly(existingLockAnotherUser.userName)
    }

    private fun createLockForDriverTable(
        driver: Driver,
        lockingUser: String,
        lockStart: LocalDateTime = LocalDateTime.now(),
        lockEnd: LocalDateTime = LocalDateTime.now().plusMinutes(5L)
    ): EditingLock {
        return lockRepository.save(
            EditingLock(
                tableName = "driver",
                entityId = driver.id!!,
                lockStart = lockStart,
                lockEnd = lockEnd,
                userName = lockingUser
            )
        )
    }
}