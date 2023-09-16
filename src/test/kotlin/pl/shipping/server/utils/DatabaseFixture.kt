package pl.shipping.server.utils

import jakarta.annotation.PostConstruct
import net.datafaker.Faker
import org.springframework.stereotype.Component
import pl.shipping.server.config.security.model.RolesDefinition
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.city.model.City
import pl.shipping.server.feature.city.repository.CityRepository
import pl.shipping.server.feature.money.model.CompanyBank
import pl.shipping.server.feature.money.model.Currency
import pl.shipping.server.feature.money.model.InvoiceExchangeType
import pl.shipping.server.feature.money.repository.CompanyBankRepository
import pl.shipping.server.feature.money.repository.CurrencyRepository
import pl.shipping.server.feature.money.repository.InvoiceExchangeTypeRepository
import pl.shipping.server.feature.transport.repository.DriverToShipmentRepository
import pl.shipping.server.feature.user.driver.model.Driver
import pl.shipping.server.feature.user.driver.repository.DriverRepository
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.role.model.UserRole
import pl.shipping.server.feature.user.role.repository.UserRoleRepository
import java.time.LocalDateTime
import java.util.stream.IntStream
import java.util.stream.Stream

@Component
class DatabaseFixture(
    private val employeeRepository: EmployeeRepository,
    private val rolesRepository: UserRoleRepository,
    private val cityRepository: CityRepository,
    private val currencyRepository: CurrencyRepository,
    private val companyBankRepository: CompanyBankRepository,
    private val invoiceExchangeTypeRepository: InvoiceExchangeTypeRepository,
    private val driverToShipmentRepository: DriverToShipmentRepository,
    private val driverRepository: DriverRepository
) {

    companion object {
        const val password = "witaj"
        private val passwordHashed = TokenService.hashPassword(password)
        private val faker = Faker()
    }

    @PostConstruct
    private fun insertStaticData() {
        insertRoles()
        insertUserForEachRole()
        insertDeletedUser()
        insertCities()
        insertFinancialData()
        insertDrivers()
    }

    fun prepareData() {
    }

    fun deleteData() {
    }

    private fun insertCities() {
        IntStream.rangeClosed(1, 3)
            .mapToObj { City(name = faker.address().city()) }
            .forEach { cityRepository.save(it) }
    }

    private fun insertRoles() {
        RolesDefinition.values()
            .map { UserRole(name = it.value) }
            .forEach { rolesRepository.save(it) }
    }

    private fun insertUserForEachRole() {
        rolesRepository.findAll().forEach { prepareEmployee(it.name) }
    }

    fun prepareEmployee(roleName: String): Employee {
        val userRole = rolesRepository.findByName(roleName)!!
        val emp = Employee(
            firstName = faker.name().firstName(),
            lastName = faker.name().lastName(),
            login = faker.name().username(),
            password = passwordHashed,
            userRole = userRole,
            email = "email@com.pl"
        )

        return employeeRepository.save(emp)
    }

    private fun insertDeletedUser(): Employee {
        val userRole = rolesRepository.findByName(RolesDefinition.Employee.value)!!
        return employeeRepository.save(prepareEmployee(userRole.name).copy(deactivated = true))
    }

    private fun insertFinancialData() {
        Stream.of("PLN", "EUR", "SEK", "GBP")
            .map { Currency(name = it) }
            .forEach { currencyRepository.save(it) }
        companyBankRepository.save(CompanyBank(id = 2, name = "Citi"))
        invoiceExchangeTypeRepository.save(InvoiceExchangeType(name = "waluta"))
    }

    private fun insertDrivers() {
        IntStream.rangeClosed(1, 2)
            .mapToObj{
                val deleted: Boolean = it % 2 > 0
                Driver( deleted = deleted, lastUsed = LocalDateTime.now(), firstName = faker.name().firstName(), lastName = faker.name().lastName(), drivingLicence = "drivingLicense$it", document = "document$it")
            }
            .forEach { driverRepository.save(it) }
    }
}