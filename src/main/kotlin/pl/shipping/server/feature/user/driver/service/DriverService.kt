package pl.shipping.server.feature.user.driver.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.driver.exception.DriverException
import pl.shipping.server.feature.user.driver.model.Driver
import pl.shipping.server.feature.user.driver.repository.DriverRepository

@Service
class DriverService(private val driverRepository: DriverRepository) {
    fun getList(activeOnly: Boolean): List<Driver> {
        return if (activeOnly) driverRepository.findByDeleted(false)
        else driverRepository.findAll()
    }

    fun upsert(driver: Driver): Driver {
        return driverRepository.save(driver)
    }

    fun deactivate(id: Int) {
        driverRepository.findById(id)
            .map { driverRepository.save(it.copy(deleted = true)) }
            .orElseThrow { DriverException("Kierowca o id $id nie istnieje") }
    }
}