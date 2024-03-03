package pl.shipping.server.feature.user.internal.employee.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.config.security.annotations.AuthorizeOwner
import pl.shipping.server.feature.user.internal.employee.model.Employee
import pl.shipping.server.feature.user.internal.employee.model.UserPermission
import pl.shipping.server.feature.user.internal.employee.service.EmployeeService

@AuthorizeOwner
@RestController
@RequestMapping("employees")
class EmployeeController(private val employeeService: EmployeeService) {

    @GetMapping
    fun getAll(): List<Employee> {
        return employeeService.getActiveEmployees()
    }

    @PostMapping
    fun save(@RequestBody employee: Employee): Employee {
        return employeeService.save(employee)
    }

    @DeleteMapping("{id}")
    fun disable(@PathVariable id: Int) {
        employeeService.disable(id)
    }

    @GetMapping("permissions")
    fun  getAvailablePermissions(): List<UserPermission> {
        return employeeService.getAllPermissions()
    }

    @PostMapping("permissions")
    fun  updatePermission(@RequestBody permission: UserPermission): UserPermission {
        return employeeService.updatePermission(permission)
    }
}