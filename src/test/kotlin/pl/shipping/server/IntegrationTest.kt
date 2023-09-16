package pl.shipping.server

import io.zonky.test.db.AutoConfigureEmbeddedDatabase
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.springframework.beans.factory.annotation.Autowired
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.test.context.ActiveProfiles
import org.springframework.test.context.TestPropertySource
import org.springframework.web.context.WebApplicationContext
import pl.shipping.server.utils.ApiHelper
import pl.shipping.server.utils.DatabaseFixture


@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("test")
@TestPropertySource(locations = ["classpath:application-test.yml"])
@AutoConfigureMockMvc
@AutoConfigureEmbeddedDatabase( provider = AutoConfigureEmbeddedDatabase.DatabaseProvider.ZONKY)
abstract class IntegrationTest {

    @Autowired
    protected lateinit var databaseFixture: DatabaseFixture

    @Autowired
    lateinit var context: WebApplicationContext

    @Autowired
    lateinit var apiHelper: ApiHelper

    @BeforeEach
    fun prepareData() {
        databaseFixture.prepareData()
    }

    @AfterEach
    fun cleanup() {
        databaseFixture.deleteData();
    }
}
