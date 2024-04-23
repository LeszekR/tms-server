package pl.shipping.server.utils

import jakarta.annotation.PostConstruct
import jakarta.transaction.Transactional
import net.datafaker.Faker
import org.springframework.context.annotation.DependsOn
import org.springframework.stereotype.Component
import pl.shipping.server.config.security.model.UserRole
import pl.shipping.server.config.security.service.TokenService
import pl.shipping.server.feature.dictionary.invoice.model.DictionaryInvoiceEntryCategory
import pl.shipping.server.feature.dictionary.invoice.repository.DictionaryFormPrintFieldIngredientRepository
import pl.shipping.server.feature.dictionary.invoice.repository.DictionaryInvoiceCategoryRepository
import pl.shipping.server.feature.finances.money.repository.CompanyBankRepository
import pl.shipping.server.feature.finances.money.repository.CurrencyRepository
import pl.shipping.server.feature.finances.money.repository.InvoiceExchangeTypeRepository
import pl.shipping.server.feature.location.model.City
import pl.shipping.server.feature.location.model.CityToZipCode
import pl.shipping.server.feature.location.model.Country
import pl.shipping.server.feature.location.model.ZipCode
import pl.shipping.server.feature.location.repository.CityRepository
import pl.shipping.server.feature.location.repository.CityToZipCodeRepository
import pl.shipping.server.feature.location.repository.CountryRepository
import pl.shipping.server.feature.location.repository.ZipCodeRepository
import pl.shipping.server.feature.transport.model.ShipmentOrder
import pl.shipping.server.feature.transport.model.ShipmentTransport
import pl.shipping.server.feature.transport.model.ShipmentType
import pl.shipping.server.feature.transport.repository.ShipmentOrderRepository
import pl.shipping.server.feature.transport.repository.ShipmentTransportRepository
import pl.shipping.server.feature.transport.repository.ShipmentTypeRepository
import pl.shipping.server.feature.user.external.contractor.model.Address
import pl.shipping.server.feature.user.external.contractor.model.Contractor
import pl.shipping.server.feature.user.external.contractor.repository.AddressRepository
import pl.shipping.server.feature.user.external.contractor.repository.ContractorRepository
import pl.shipping.server.feature.user.external.customer.model.Customer
import pl.shipping.server.feature.user.external.customer.repository.CustomerRepository
import pl.shipping.server.feature.user.external.driver.model.Driver
import pl.shipping.server.feature.user.external.driver.repository.DriverRepository
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.repository.EmployeeRepository
import pl.shipping.server.feature.user.internal.employee.repository.UserPermissionRepository
import java.time.LocalDate
import java.time.LocalDateTime
import java.util.stream.IntStream

@DependsOn("authenticationService") //make sure auth checks roles
@Component
class DatabaseFixture(
    private val employeeRepository: EmployeeRepository,
    private val permissionRepository: UserPermissionRepository,
    private val cityRepository: CityRepository,
    private val currencyRepository: CurrencyRepository,
    private val companyBankRepository: CompanyBankRepository,
    private val invoiceExchangeTypeRepository: InvoiceExchangeTypeRepository,
    private val driverRepository: DriverRepository,
    private val contractorRepository: ContractorRepository,
    private val addressRepository: AddressRepository,
    private val zipCodeRepository: ZipCodeRepository,
    private val cityToZipCodeRepository: CityToZipCodeRepository,
    private val countryRepository: CountryRepository,
    private val customerRepository: CustomerRepository,
    private val dictionaryInvoiceCategoryRepository: DictionaryInvoiceCategoryRepository,
    private val dictionaryFormPrintFieldIngredientRepository: DictionaryFormPrintFieldIngredientRepository,
    private val shipmentTypeRepository: ShipmentTypeRepository,
    private val shipmentOrderRepository: ShipmentOrderRepository,
    private val shipmentTransportRepository: ShipmentTransportRepository,
) {

    companion object {
        const val password = "witaj"
        val passwordHashed = TokenService.hashPassword(password)
        val faker = Faker()
    }

    @PostConstruct
    private fun insertStaticData() {
        insertUserForEachRole()
        insertDeletedUser()
        insertLocationData()
        insertDrivers()
        insertContractors()
        insertShipmentTypes()
        insertDictionaryInvoiceCategories()
    }

    private fun insertShipmentTypes() {
        ShipmentType.getAll().forEach{shipmentTypeRepository.save(ShipmentType(name = it))}
    }

    private fun insertLocationData() {
        val countries = countryRepository.saveAll(
            mutableListOf(
                Country("PL", "Polska", "PL"),
                Country("DE", "Niemcy", "DE"),
                Country("SE", "Szwecja", "SE"),
            )
        )

        val zipCodes = countries
            .map { country -> ZipCode(id = "${country.countryCode}-1", country = country, "${country.countryCode}1") }
            .map { zipCodeRepository.save(it) }
            .toList()

        val cities: List<City> = IntStream.rangeClosed(1, 3)
            .mapToObj { City(name = faker.address().city()) }
            .map { cityRepository.save(it) }
            .toList()


        val cityToZip: List<CityToZipCode> = zipCodes.flatMap { zip ->
            cities.map { city -> cityToZipCodeRepository.save(CityToZipCode(city = city, zipCode = zip)) }
        }.toList()
    }

    private fun insertUserForEachRole() {
        permissionRepository.findAll().forEach { prepareEmployee(it) }
    }

    fun prepareEmployee(userRole: UserRole, deactivated: Boolean = false): Employee {
        val permission = permissionRepository.findByRole(userRole)!!
        return prepareEmployee(permission, deactivated)
    }

    fun prepareEmployee(permission: UserPermission, deactivated: Boolean = false): Employee {
        val emp = Employee(
            firstName = faker.name().firstName(),
            lastName = faker.name().lastName(),
            login = faker.name().username(),
            password = passwordHashed,
            deactivated = deactivated,
            userPermission = permission,
            email = "email@com.pl"
        )

        return employeeRepository.save(emp)
    }

    fun getEmployees(): List<Employee> {
        return employeeRepository.findAll()
    }

    private fun insertDeletedUser(): Employee {
        val userRole = permissionRepository.findByRole(UserRole.spedytor)!!
        return employeeRepository.save(prepareEmployee(userRole).copy(deactivated = true))
    }

//    private fun insertFinancialData() {
//        Stream.of("PLN", "EUR", "SEK", "GBP")
//            .map { Currency(name = it) }
//            .forEach { currencyRepository.save(it) }
//        companyBankRepository.save(CompanyBank(id = 2, name = "Citi"))
//        invoiceExchangeTypeRepository.save(InvoiceExchangeType(name = "waluta"))
//    }

    private fun insertDrivers() {
        IntStream.rangeClosed(1, 2)
            .mapToObj {
                val deleted: Boolean = it % 2 > 0
                Driver(
                    deleted = deleted,
                    lastUsed = LocalDate.now(),
                    firstName = faker.name().firstName(),
                    lastName = faker.name().lastName(),
                    drivingLicence = "drivingLicense$it",
                    document = "document$it"
                )
            }
            .forEach { driverRepository.save(it) }
    }

    @Transactional
    fun insertContractors(numberOfContractors: Int = 2, deleted: Boolean? = null): List<Contractor> {
        val cityToZipCode = cityToZipCodeRepository.findAll()[0]

        return IntStream.rangeClosed(1, numberOfContractors)
            .mapToObj {
                val deletionStatus = deleted ?: (it % 2 > 0)
                prepareContractor(cityToZipCode, deletionStatus)
            }
            .map { contractorRepository.save(it) }
            .toList()
    }

    private fun prepareContractor(cityToZipCode: CityToZipCode, deletionStatus: Boolean = false): Contractor {
        val address = Address(
            name = faker.company().name(),
            zipCode2 = faker.address().zipCode(),
            building = faker.address().buildingNumber(),
            apartment = faker.address().streetAddressNumber(),
            street = faker.address().streetName(),
            cityToZipCode = cityToZipCode
        )

        return Contractor(
            deleted = deletionStatus,
            lastUsed = LocalDateTime.now(),
            shortName = faker.company().name(),
            language = "PL",
            markets = "PL",
            vatId = faker.company().suffix(),
            contactAddress = address,
            office = address,
            symfName = "symfName x",
            vatVerificationDate = LocalDateTime.now()
        )
    }

    @Transactional
    fun insertCustomer(): Customer {
        val cityToZipCode = cityToZipCodeRepository.findAll().first()
        val contractor = contractorRepository.save(prepareContractor(cityToZipCode))

        val customer = Customer(
            contractor = contractor,
            clientForeignExchange = "PL",
            regularCurrencyDate = "test",
            transportCurrencyDate = "asd",
        )

        return customerRepository.save(customer)
    }


    private fun insertDictionaryInvoiceCategories() {
        IntStream.rangeClosed(1, 3)
            .mapToObj {
                DictionaryInvoiceEntryCategory(
                    name = "category of costs $it",
                    isSale = false,
                    bookkeepingAccount = "401-55-$it"
                )
            }
            .forEach { dictionaryInvoiceCategoryRepository.save(it) }
    }

    @Transactional
    fun insertOrderData() {
        val customerId: Int = customerRepository.findAll().firstOrNull()?.id ?: insertCustomer().id!!
        val shipmentOrder = shipmentOrderRepository.save(ShipmentOrder(type = ShipmentType.trp, customerId = customerId))

        /*
        * select  from zlecenie_trp where nr_zlec_naszego = 1904944;
        * FK -> id_zlec = 16960, PK nr_zlec_naszego= 1904944
        * select * from zlecenie where id = 16960;
        * shipmentTransportRepository.save(ShipmentTransport(shipmentOrderId = 456, market = faker.commerce().productName()))
        * */
        val shipmentTransport = ShipmentTransport(id = shipmentOrder.id!!, shipmentOrderId = shipmentOrder.id!!, market = faker.commerce().productName(),)
        shipmentTransportRepository.save(shipmentTransport)
    }
}

