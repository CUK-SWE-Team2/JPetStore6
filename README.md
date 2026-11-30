MyBatis JPetStore
=================

[![Java CI](https://github.com/mybatis/jpetstore-6/actions/workflows/ci.yaml/badge.svg)](https://github.com/mybatis/jpetstore-6/actions/workflows/ci.yaml)
[![Container Support](https://github.com/mybatis/jpetstore-6/actions/workflows/support.yaml/badge.svg)](https://github.com/mybatis/jpetstore-6/actions/workflows/support.yaml)
[![Coverage Status](https://coveralls.io/repos/github/mybatis/jpetstore-6/badge.svg?branch=master)](https://coveralls.io/github/mybatis/jpetstore-6?branch=master)
[![Docs](https://img.shields.io/badge/docs-mybatis.org-blue?logo=github)](https://mybatis.org/jpetstore-6/)
[![License](https://img.shields.io/:license-apache-brightgreen.svg)](https://www.apache.org/licenses/LICENSE-2.0.html)

![mybatis-jpetstore](https://mybatis.org/images/mybatis-logo.png)

JPetStore 6 is a full web application built on top of MyBatis 3, Spring 5 and Stripes.

## Other versions that you may want to know about

- JPetstore on top of Spring, Spring MVC, MyBatis 3, and Spring Security https://github.com/making/spring-jpetstore
- JPetstore with Vaadin and Spring Boot with Java Config https://github.com/igor-baiborodine/jpetstore-6-vaadin-spring-boot
- JPetstore on MyBatis Spring Boot Starter https://github.com/kazuki43zoo/mybatis-spring-boot-jpetstore

## Run on Application Server
Running JPetStore sample under Tomcat (using the [cargo-maven2-plugin](https://codehaus-cargo.github.io/cargo/Maven2+plugin.html)).

- Clone this repository

  ```
  $ git clone https://github.com/mybatis/jpetstore-6.git
  ```

- Build war file

  ```
  $ cd jpetstore-6
  $ ./mvnw clean package
  ```

- Startup the Tomcat server and deploy web application

  ```
  $ ./mvnw cargo:run -P tomcat9
  ```

  > Note:
  >
  > We provide maven profiles per application server as follow:
  >
  > | Profile             | Description                         |
  > | ------------------- | ----------------------------------- |
  > | tomcat9 (preferred) | Running under the Tomcat 9.0        |
  > | glassfish5          | Running under the GlassFish 5       |
  > | jetty12-ee8         | Running under the Jetty 12          |
  > | liberty26-ee8       | Running under the WebSphere Liberty |
  > | payara5             | Running under the Payara 5          |
  > | resin4              | Running under the Resin 4           |
  > | tomee8              | Running under the TomEE 8.0         |
  > | wildfly26           | Running under the WildFly 26        |

- Run application in browser http://localhost:8080/jpetstore/
- Press Ctrl-C to stop the server.

- When using 'glassfish5', it must run under java 8 as it does not work with newer versions.  The code is set to 'D:/jdk/jdk-1.8.0.501'.  Your usage likely differs, so simply call with '-Dcargo.java.home=PATH-TO-JDK8'.
- When using 'payara', the full maven buil must run under java 17, this is unlike glassfish5 due to how it connects with cargo.  In that case, use '-Denforcer.skip=true' to accomplish.

## Database location

JPetStore uses a file-backed HSQLDB database. By default, its files are stored under
`<user.home>/.jpetstore/data`, with the base name `jpetstore`. To override this
location, set `JPETSTORE_DB_DIR` to a writable absolute directory before launching
the server. For example, on PowerShell:

```powershell
$env:JPETSTORE_DB_DIR = Join-Path $env:LOCALAPPDATA 'JPetStore\data'
.\mvnw.cmd clean package
.\mvnw.cmd cargo:run -P tomcat9
```

Keep this directory outside `target`, the deployed WAR and the application server's
generated directories. Use a separate database directory per running server. For
container replacement, mount a persistent volume and point `JPETSTORE_DB_DIR` at
the mounted directory inside the container.

On first startup the app creates the catalog and its sample rows, then records
completion in `JPETSTORE_BOOTSTRAP`. Migration version 1 creates the pet detail
tables and loads the five pilot profiles. Existing file databases created before
version 1 receive the same migration at startup. The migration commits the
pilot data and the version record together. Later starts reuse the stored data.
If tables exist without the bootstrap table, startup stops for inspection.

Stop Tomcat normally before backing up or copying the database directory.
For manual verification, set `JPETSTORE_DB_DIR` to a separate test directory before
starting Tomcat. Use that same directory for the restart check and restore your
development setting afterward.

### Demo reviews

Migration version 3 automatically loads two sample reviews for each of the
16 catalog products from `demo-review-seed.sql`, which ships inside the WAR.
It runs once on new and existing databases, refreshes the earlier samples,
and preserves reviews from regular accounts. The fictional review scenarios
use animal references listed in the seed file. The demo authors have no login
credentials or purchase history. Regular review submissions still require a
purchase.

## Run on Docker
```
docker build . -t jpetstore
docker run -p 8080:8080 jpetstore
```
or with Docker Compose:
```
docker compose up -d
```

## Try integration tests

Perform integration tests for screen transition.
Cargo starts the test server with a separate file database below the JVM temporary
directory, using a per-build directory. Mapper tests continue to use in-memory
databases, and the persistence tests use JUnit temporary directories.

```
$ ./mvnw clean verify -P tomcat9
```
