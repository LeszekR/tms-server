package pl.shipping.server.feature.user.employee.controller

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RestController
import pl.shipping.server.config.security.annotations.AuthorizeOwner
import pl.shipping.server.feature.user.employee.model.Employee
import pl.shipping.server.feature.user.employee.service.EmployeeService

@RestController
@RequestMapping("employee")
class EmployeeController(private val employeeService: EmployeeService) {

    @GetMapping
    fun getAll(): List<Employee> {
        return employeeService.findAll()
    }

    @AuthorizeOwner
    @PostMapping
    fun save(): String {
        return "TODO, NOT IMPLEMENTED. CREATED FOR TESTING SECURITY"
    }
}