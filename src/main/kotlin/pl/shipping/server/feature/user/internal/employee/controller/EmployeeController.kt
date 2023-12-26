package pl.shipping.server.feature.user.employee.controller

import org.springframework.web.bind.annotation.*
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
    fun save(@RequestBody employee: Employee): Employee {
        return employeeService.save(employee)
    }

    @AuthorizeOwner
    @DeleteMapping("{id}")
    fun disable(@PathVariable id: Int) {
        employeeService.disable(id)
    }
}