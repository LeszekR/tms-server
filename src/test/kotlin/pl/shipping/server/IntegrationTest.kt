package pl.shipping.server

import io.zonky.test.db.AutoConfigureEmbeddedDatabase
import org.junit.jupiter.api.AfterEach
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.context.TestPropertySource
import org.springframework.web.context.WebApplicationContext


@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
@TestPropertySource(locations = ["classpath:application-test.yml"])
@AutoConfigureMockMvc
@AutoConfigureEmbeddedDatabase( provider = AutoConfigureEmbeddedDatabase.DatabaseProvider.ZONKY)
abstract class IntegrationTest {

    @Autowired
    protected lateinit var fixture: Fixture

    @Autowired
    lateinit var context: WebApplicationContext

    @Autowired
    lateinit var apiHelper: ApiHelper

    @AfterEach
    fun cleanup() {
        fixture.deleteData();
    }
}
