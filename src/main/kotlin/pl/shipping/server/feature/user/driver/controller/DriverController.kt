package pl.shipping.server.feature.user.driver.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.user.driver.model.Driver
import pl.shipping.server.feature.user.driver.service.DriverService

@RestController
@RequestMapping("drivers")
class DriverController(private val driverService: DriverService) {

    @GetMapping
    fun getList(@RequestParam(required = false, defaultValue = "true") activeOnly: Boolean): List<Driver> {
        return driverService.getList(activeOnly)
    }

    @PostMapping
    fun upsert(@RequestBody driver: Driver): Driver {
        return driverService.upsert(driver)
    }

    @DeleteMapping("{id}")
    fun deactivate(@PathVariable id: Int) {
        driverService.deactivate(id)
    }
}