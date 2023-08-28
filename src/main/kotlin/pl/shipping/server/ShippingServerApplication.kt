package pl.shipping.server

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class ShippingServerApplication

fun main(args: Array<String>) {
	runApplication<ShippingServerApplication>(*args)
}
