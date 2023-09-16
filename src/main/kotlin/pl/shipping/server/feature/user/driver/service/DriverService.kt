package pl.shipping.server.feature.user.driver.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository

@Service
class DriverService(private val employeeRepository: EmployeeRepository) {

}