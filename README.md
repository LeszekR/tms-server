## Table of contents
- [Intro](#intro)
- [Requirements](#requirements)
- [How to run locally](#how-to-run-locally)


### Intro 
Shipping Server. More info soon


### Requirements 
JDK 17, Maven 3.6+, PostgresDB (optional, more info in [How to run locally](#how-to-run-locally))

### How to run locally 
In `src/main/java/resources` lookup for `application-dev.yml_template`. Make a copy of it called `application-dev.yml`.
This file is included in the .gitignore, so you can safely put your private setup there like db password without fear of committing the file by mistake.
TODO add support for zonky in dev profile