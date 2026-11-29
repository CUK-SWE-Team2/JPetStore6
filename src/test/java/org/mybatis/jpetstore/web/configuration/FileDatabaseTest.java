/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
package org.mybatis.jpetstore.web.configuration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.file.Path;
import java.sql.SQLException;
import java.util.Collections;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.domain.Cart;
import org.mybatis.jpetstore.domain.Item;
import org.mybatis.jpetstore.domain.Order;
import org.mybatis.jpetstore.domain.PetDetail;
import org.mybatis.jpetstore.domain.PetFact;
import org.mybatis.jpetstore.service.AccountService;
import org.mybatis.jpetstore.service.CatalogService;
import org.mybatis.jpetstore.service.OrderService;
import org.mybatis.jpetstore.service.PetDetailService;
import org.springframework.context.support.FileSystemXmlApplicationContext;
import org.springframework.core.env.MapPropertySource;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;

class FileDatabaseTest {

  @TempDir
  Path databaseDirectory;

  @Test
  void bootstrapsOnceAndPreservesDataAcrossContexts() {
    Order order = new Order();
    try (FileSystemXmlApplicationContext application = openApplication()) {
      CatalogService catalog = application.getBean(CatalogService.class);
      assertThat(catalog.getCategory("DOGS").getName()).isEqualTo("Dogs");
      assertThat(catalog.getProduct("K9-BD-01").getName()).isEqualTo("Bulldog");
      Item item = catalog.getItem("EST-6");
      assertThat(item.getProduct().getProductId()).isEqualTo("K9-BD-01");
      Account account = application.getBean(AccountService.class).getAccount("j2ee");
      assertThat(account).isNotNull();
      OrderService orders = application.getBean(OrderService.class);
      assertThat(orders.getOrdersByUsername("j2ee")).isEmpty();
      Cart cart = new Cart();
      cart.addItem(item, true);
      order.initOrder(account, cart);
      orders.insertOrder(order);

      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      jdbc.update("INSERT INTO CATEGORY (CATID, NAME) VALUES (?, ?)", "TEST", "Persistent category");
      jdbc.update("UPDATE PRODUCT SET NAME = ? WHERE PRODUCTID = ?", "Persistent product", "K9-BD-01");
    }

    assertThat(databaseDirectory.resolve("jpetstore.script")).exists();
    assertThat(databaseDirectory.resolve("jpetstore.lck")).doesNotExist();

    try (FileSystemXmlApplicationContext application = openApplication()) {
      CatalogService catalog = application.getBean(CatalogService.class);
      assertThat(catalog.getCategory("TEST").getName()).isEqualTo("Persistent category");
      assertThat(catalog.getProduct("K9-BD-01").getName()).isEqualTo("Persistent product");
      OrderService orders = application.getBean(OrderService.class);
      assertThat(orders.getOrdersByUsername("j2ee")).extracting(Order::getOrderId).containsExactly(order.getOrderId());
      assertThat(orders.getOrder(order.getOrderId()).getLineItems()).hasSize(1);
    }
  }

  @Test
  void migratesAnExistingDatabaseAndReadsCurrentPetDetailsAfterRestart() throws Exception {
    FileDatabase existingDatabase = new FileDatabase(databaseDirectory.toString());
    ResourceDatabasePopulator catalog = new ResourceDatabasePopulator(
        new ClassPathResource("database/jpetstore-hsqldb-schema.sql"),
        new ClassPathResource("database/jpetstore-hsqldb-dataload.sql"));
    catalog.execute(existingDatabase);
    JdbcTemplate existing = new JdbcTemplate(existingDatabase);
    existing.execute("CREATE TABLE JPETSTORE_BOOTSTRAP (VERSION INT NOT NULL PRIMARY KEY)");
    existing.update("UPDATE PRODUCT SET DESCN = 'Preserved description' WHERE PRODUCTID = 'K9-BD-01'");
    existingDatabase.shutdown();

    try (FileSystemXmlApplicationContext application = openApplication()) {
      assertThat(application.getBean(CatalogService.class).getProduct("K9-BD-01").getDescription())
          .isEqualTo("Preserved description");
      PetDetailService details = application.getBean(PetDetailService.class);
      PetDetail bulldog = details.getPetDetailByProductId("K9-BD-01").orElseThrow();
      assertThat(details.getPetProfileByProductId("K9-BD-01"))
          .hasValueSatisfying(profile -> assertThat(profile.getProductId()).isEqualTo("K9-BD-01"));
      assertThat(bulldog.getProfile().getBreedName()).isEqualTo("Bulldog");
      assertThat(bulldog.getFacts()).hasSize(4);
      assertThat(bulldog.getFacts()).filteredOn(fact -> "UNKNOWN".equals(fact.getVerificationStatus())).hasSize(1);
      assertThat(bulldog.getFacts()).filteredOn(fact -> "GROUP".equals(fact.getScopeLevel())).hasSize(1);
      PetFact caution = bulldog.getFacts().stream().filter(fact -> "breathing_heat".equals(fact.getFactKey()))
          .findFirst().orElseThrow();
      assertThat(caution.getScopeLevel()).isEqualTo("BREED");
      assertThat(caution.getSources()).hasSize(2).allSatisfy(source -> assertThat(source.getCheckedOn()).isNotNull());
      assertThat(details.getPetSourcesByProductId("K9-BD-01")).hasSize(3);
      assertThat(details.getPetDetailByProductId("MISSING")).isEmpty();
      assertThat(details.getPetDetailByProductId(null)).isEmpty();
      assertThat(details.getPetDetailByProductId("FI-SW-01")).hasValueSatisfying(detail -> {
        assertThat(detail.getProfile()).isNull();
        assertThat(detail.getFacts()).isEmpty();
      });
      assertThat(details.getPetFactsByProductId("FI-SW-01")).isEmpty();
      assertThat(details.getPetSourcesByProductId("FI-SW-01")).isEmpty();

      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      jdbc.update("INSERT INTO pet_profile (product_id, animal_group) VALUES ('FI-SW-01', 'FISH')");
      jdbc.update("INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, "
          + "verification_status) VALUES ('K9-BD-01', 'breathing_heat', 'PRECAUTION', 'BREED', 'Bulldog', 2, 'UNKNOWN')");
    }

    try (FileSystemXmlApplicationContext application = openApplication()) {
      PetDetailService details = application.getBean(PetDetailService.class);
      assertThat(details.getPetProfileByProductId("FI-SW-01"))
          .hasValueSatisfying(profile -> assertThat(profile.getBreedName()).isNull());
      assertThat(details.getPetFactsByProductId("FI-SW-01")).isEmpty();
      assertThat(details.getPetFactsByProductId("K9-BD-01"))
          .filteredOn(fact -> "breathing_heat".equals(fact.getFactKey())).singleElement().satisfies(fact -> {
            assertThat(fact.getRevisionNo()).isEqualTo(2);
            assertThat(fact.getVerificationStatus()).isEqualTo("UNKNOWN");
            assertThat(fact.getSources()).isEmpty();
          });
      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM JPETSTORE_BOOTSTRAP", Integer.class)).isEqualTo(1);
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM pet_fact", Integer.class)).isEqualTo(23);
    }
  }

  @Test
  void leavesAnUnmarkedDatabaseWithExistingTablesUntouched() throws Exception {
    FileDatabase database = new FileDatabase(databaseDirectory.toString());
    JdbcTemplate jdbc = new JdbcTemplate(database);
    jdbc.execute("CREATE TABLE EXISTING_DATA (ID INT PRIMARY KEY)");
    jdbc.update("INSERT INTO EXISTING_DATA VALUES (1)");
    database.shutdown();

    assertThatThrownBy(database::initialize).isInstanceOf(SQLException.class).hasMessageContaining("incomplete");
    assertThat(databaseDirectory.resolve("jpetstore.lck")).doesNotExist();
    try {
      assertThat(jdbc.queryForObject("SELECT ID FROM EXISTING_DATA", Integer.class)).isEqualTo(1);
    } finally {
      database.shutdown();
    }
  }

  private FileSystemXmlApplicationContext openApplication() {
    FileSystemXmlApplicationContext application = new FileSystemXmlApplicationContext();
    application.getEnvironment().getPropertySources().addFirst(new MapPropertySource("testDatabase",
        Collections.singletonMap("JPETSTORE_DB_DIR", databaseDirectory.toString())));
    application.setConfigLocation("file:src/main/webapp/WEB-INF/applicationContext.xml");
    application.refresh();
    return application;
  }
}
