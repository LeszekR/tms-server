## Shipping Server

[![pipeline status](https://gitlab.com/spelema/shipping-server/badges/master/pipeline.svg)](https://gitlab.com/spelema/shipping-server/-/commits/master)

[![coverage report](https://gitlab.com/spelema/shipping-server/badges/master/coverage.svg)](https://gitlab.com/spelema/shipping-server/-/commits/master)

[![Latest Release](https://gitlab.com/spelema/shipping-server/-/badges/release.svg)](https://gitlab.com/spelema/shipping-server/-/releases)


## Table of contents
- [Intro](#intro)
- [Requirements](#requirements)
- [How to run locally](#how-to-run-locally)
- [Liquibase](#liquibase)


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
Wszystkie zmiany bazodanowe muszą być wprowadzone za pomocą liquibase. 
W katalogu `resources.db.changelog` znajdują się dwa podfoldery: **dev** i **prod**
Prod zawiera zmiany dla istniejącej, produkcyjnej schemy, dev natomiast zawiera dodatkowo schemę wraz z danymi.
Changelog dev ma zastosowanie jedynie pod testy integracyjne oraz przygotowanie lokalnego środowiska developerskiego. 

**Dodanie nowej zmiany:**
1. Katalogu `resources.db.changelog.prod` utwórz nowy plik o nazwie `db.changelog-XX.xml` gdzie `XX` to numer taska z gitlaba.
2. W utworzonym pliku zawszyj następującą treść:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<databaseChangeLog
        xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
        xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
  http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">

    <changeSet id="XX" author="YYY">
        <!--  CHANGES HERE    -->
    </changeSet>
</databaseChangeLog>

```
XX - numer zadania z gitlaba
YYY - nick autora


3. Do pliku `db.changelog-master.xml` dodaj następującą linijkę:  `<include file="db.changelog-XX.xml" relativeToChangelogFile="true"/>`