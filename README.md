## Shipping Server

[![pipeline status](https://gitlab.com/spelema/shipping-server/badges/master/pipeline.svg)](https://gitlab.com/spelema/shipping-server/-/commits/master)

[![coverage report](https://gitlab.com/spelema/shipping-server/badges/master/coverage.svg)](https://gitlab.com/spelema/shipping-server/-/commits/master)

[![Latest Release](https://gitlab.com/spelema/shipping-server/-/badges/release.svg)](https://gitlab.com/spelema/shipping-server/-/releases)


## Table of contents
- [Intro](#intro)
- [Requirements](#requirements)
- [How to run locally](#how-to-run-locally)
- [Liquibase](#liquibase)
- [External Api](#external-api)


### Intro
Shipping Server. More info soon


### Requirements
JDK 17, Maven 3.6+, PostgresDB (optional, more info in [How to run locally](#how-to-run-locally))

### How to run locally
First you need to prepare database in order to work locally. Assuming you have a working database, go to [shipping files repository](https://gitlab.com/spelema/shipping_support_files)
and follow the instructions on how to prepare local DB. 

In `src/main/java/resources` lookup for `application-dev.yml_template`. Make a copy of it called `application-dev.yml`.
This file is included in the .gitignore, so you can safely put your private setup there like db password without fear of committing the file by mistake.

### Liquibase
All database changes must be introduced using Liquibase.


**Adding a new change:**
1. In the `resources.db.changelog` directory, create a new file named `db.changelog-XX.xml` where `XX` is the task number from GitLab.
2. Include the following content in the created file:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<databaseChangeLog
        xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
        xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
  http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">

    <changeSet id="XX" author="YY">
        <!--  CHANGES HERE    -->
    </changeSet>
</databaseChangeLog>
```

XX - task number from GitLab
YY - author's nickname

3. Add the following line to the `db.changelog-master.xml` file: `<include file="db.changelog-XX.xml" relativeToChangelogFile="true"/>`


### External Api
#### VIES
To obtain the key and id one must follow the steps below:
1. Visit website https://viesapi.eu/vies-rest-api-documentation/ and follow the steps in paragraph "Production service"
2. In order to use the api one must paste the key and id in the application-dev.yml file under the 
api.vies.id and api.vies.key.

#### Exchange Rate

For now exchange rate values are fetched from `Narodowy Bank Polski` (NBP) which is valid for Poland based users.
In order to use other sources of exchange rate please do the following:

1. Add new `SupportedCountry` enum value that will correspond to origin of introduced api.
2. Find `ExchangeRateApi` and create new class that will implement it. Lookup `NbpExchangeRateApi` for reference.
