package pl.shipping.server.feature.user.employee.service

import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository

@Service
class EmployeeService(private val employeeRepository: EmployeeRepository) {

    fun findAll(): List<Employee> {
        return employeeRepository.findAll();
    }
}