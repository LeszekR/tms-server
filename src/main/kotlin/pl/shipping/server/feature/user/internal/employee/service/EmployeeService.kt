package pl.shipping.server.feature.user.employee.service

import org.springframework.data.repository.findByIdOrNull
import org.springframework.stereotype.Service
import pl.shipping.server.feature.user.employee.exception.EmployeeException
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.repository.EmployeeRepository

@Service
class EmployeeService(private val employeeRepository: EmployeeRepository) {

    fun findAll(): List<Employee> {
        return employeeRepository.findAll();
    }

    fun disable(id: Int) {
        val employee = employeeRepository.findByIdOrNull(id) ?: throw EmployeeException("Użytkownik o takim id nie istnieje")
        employeeRepository.save(employee.copy(deactivated = true))
    }

    fun save(employee: Employee): Employee {
        return employeeRepository.save(employee)
    }
}