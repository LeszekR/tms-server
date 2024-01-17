package pl.shipping.server.feature.ferry.controller

import org.springframework.web.bind.annotation.*
import pl.shipping.server.feature.ferry.model.FerryRoute
import pl.shipping.server.feature.ferry.service.FerryService

@RestController
@RequestMapping("ferries")
class FerryController(private val ferryService: FerryService) {

    @GetMapping
    fun list(): List<FerryRoute> {
        return ferryService.getList()
    }

    @PostMapping
    fun save(@RequestBody ferryRoute: FerryRoute): FerryRoute {
        return ferryService.upsert(ferryRoute)
    }

    @DeleteMapping("{id}")
    fun deactivate(@PathVariable id: Short) {
        ferryService.deactivate(id)
    }
}