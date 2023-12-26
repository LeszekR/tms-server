package pl.shipping.server.feature.user.driver.repository

import org.springframework.data.jpa.repository.JpaRepository
import pl.shipping.server.feature.user.driver.model.Driver

interface DriverRepository: JpaRepository<Driver, Int> {
    fun findByDeleted(deleted: Boolean): List<Driver>

    fun countByFirstNameAndLastNameAndDrivingLicenceAndDocument(
        firstName: String,
        lastName: String,
        drivingLicence: String,
        document: String
    ): Int
}