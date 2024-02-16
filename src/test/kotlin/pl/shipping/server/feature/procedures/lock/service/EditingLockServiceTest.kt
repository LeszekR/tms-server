package pl.shipping.server.feature.procedures.lock.service

import org.assertj.core.api.Assertions.assertThat
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Test
import pl.shipping.server.IntegrationTest

import org.junit.jupiter.api.Assertions.*
import org.springframework.beans.factory.annotation.Autowired
import pl.shipping.server.feature.procedures.lock.dto.EditingLockRequestDto
import pl.shipping.server.feature.procedures.lock.model.EditingLock
import pl.shipping.server.feature.procedures.lock.repository.EditingLockRepository
import pl.shipping.server.feature.user.external.driver.model.Driver
import pl.shipping.server.feature.user.external.driver.repository.DriverRepository
import java.time.LocalDateTime

class EditingLockServiceTest : IntegrationTest() {

    @Autowired
    lateinit var lockRepository: EditingLockRepository

    @Autowired
    lateinit var driverRepository: DriverRepository

    @Autowired
    lateinit var editingLockService: EditingLockService

    @AfterEach
    fun cleanupAfterTests() {
        lockRepository.deleteAll()
    }

    @Test
    fun `should remove all outdated locks`() {
        //given
        val caller = databaseFixture.getEmployees().first()
        val driver = driverRepository.findAll()[0]

        createLockForDriverTable(driver, caller.login, LocalDateTime.now().minusMinutes(1L))
        createLockForDriverTable(driver, caller.login, LocalDateTime.now().minusMinutes(5L))

        val active = createLockForDriverTable(driver, caller.login, LocalDateTime.now().plusMinutes(1L))

        //when
        editingLockService.cleanupOutdatedLocks()

        //then
        val allLocksLeft = lockRepository.findAll()
        assertThat(allLocksLeft)
            .extracting("id")
            .containsOnly(active.id)
    }
    private fun createLockForDriverTable(
        driver: Driver,
        lockingUser: String,
        lockEnd: LocalDateTime = LocalDateTime.now().plusMinutes(5L)
    ): EditingLock {
        return lockRepository.save(
            EditingLock(
                tableName = "driver",
                entityId = driver.id!!,
                lockEnd = lockEnd,
                userName = lockingUser
            )
        )
    }
}