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
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.mybatis.jpetstore.domain.Account;
import org.mybatis.jpetstore.domain.Cart;
import org.mybatis.jpetstore.domain.Item;
import org.mybatis.jpetstore.domain.Order;
import org.mybatis.jpetstore.domain.PetDetail;
import org.mybatis.jpetstore.domain.PetFact;
import org.mybatis.jpetstore.domain.Product;
import org.mybatis.jpetstore.domain.Review;
import org.mybatis.jpetstore.domain.ReviewCriteria;
import org.mybatis.jpetstore.domain.ReviewEvaluation;
import org.mybatis.jpetstore.service.AccountService;
import org.mybatis.jpetstore.service.CatalogService;
import org.mybatis.jpetstore.service.OrderService;
import org.mybatis.jpetstore.service.PetDetailService;
import org.mybatis.jpetstore.service.ReviewService;
import org.springframework.context.support.FileSystemXmlApplicationContext;
import org.springframework.core.env.MapPropertySource;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;

class FileDatabaseTest {

  @TempDir
  Path databaseDirectory;

  @Test
  void createsReviewSchemaInALegacyDatabaseBeforeSeeding() throws Exception {
    FileDatabase database = new FileDatabase(databaseDirectory.toString());
    ResourceDatabasePopulator catalog = new ResourceDatabasePopulator(
        new ClassPathResource("database/jpetstore-hsqldb-schema.sql"),
        new ClassPathResource("database/jpetstore-hsqldb-dataload.sql"));
    catalog.execute(database);
    JdbcTemplate jdbc = new JdbcTemplate(database);
    jdbc.execute("DROP TABLE review_evaluation");
    jdbc.execute("DROP TABLE product_review");
    jdbc.execute("CREATE TABLE JPETSTORE_BOOTSTRAP (VERSION INT NOT NULL PRIMARY KEY)");
    jdbc.update("UPDATE product SET DESCN = 'Legacy catalog' WHERE productid = 'K9-BD-01'");
    database.shutdown();

    for (int restart = 0; restart < 2; restart++) {
      try (FileSystemXmlApplicationContext application = openApplication()) {
        assertThat(application.getBean(CatalogService.class).getProduct("K9-BD-01").getDescription())
            .isEqualTo("Legacy catalog");
        assertThat(application.getBean(ReviewService.class).countReviews("K9-BD-01")).isEqualTo(2);
        JdbcTemplate migrated = new JdbcTemplate(application.getBean(DataSource.class));
        assertThat(migrated.queryForObject("SELECT COUNT(*) FROM review_evaluation", Integer.class)).isPositive();
      }
    }
  }

  @Test
  void bootstrapsOnceAndPreservesDataAcrossContexts() {
    Order order = new Order();
    try (FileSystemXmlApplicationContext application = openApplication()) {
      CatalogService catalog = application.getBean(CatalogService.class);
      assertThat(catalog.getCategory("DOGS").getName()).isEqualTo("Dogs");
      assertThat(catalog.getProduct("K9-BD-01").getName()).isEqualTo("Bulldog");
      Item item = catalog.getItem("EST-6");
      assertThat(item.getProduct().getProductId()).isEqualTo("K9-BD-01");
      assertThat(item.getProduct().getDescription())
          .contains("/images/catalog/english-bulldog.jpg", "Friendly dog from England")
          .doesNotContain("/images/dog2.gif");
      assertThat(catalog.getProduct("K9-DL-01").getDescription()).contains("/images/catalog/dalmatian.jpg");
      assertThat(catalog.getProduct("K9-RT-02").getDescription()).contains("/images/catalog/labrador-retriever.jpg");
      assertThat(catalog.getProduct("FI-FW-01").getDescription()).contains("/images/fish3.gif");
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
    ResourceDatabasePopulator pilot = new ResourceDatabasePopulator(
        new ClassPathResource("database/pet-detail-schema.sql"),
        new ClassPathResource("database/pet-detail-pilot-seed.sql"));
    pilot.setSqlScriptEncoding("UTF-8");
    pilot.execute(existingDatabase);
    JdbcTemplate existing = new JdbcTemplate(existingDatabase);
    existing.execute("CREATE TABLE JPETSTORE_BOOTSTRAP (VERSION INT NOT NULL PRIMARY KEY)");
    existing.update("UPDATE PRODUCT SET DESCN = 'Preserved description' WHERE PRODUCTID = 'K9-BD-01'");
    existing.update("INSERT INTO product_review (productid, userid, rating, content) VALUES (?, ?, ?, ?)", "K9-BD-01",
        "j2ee", 5, "기존 후기");
    String sampleAuthor = "demo-review-author-sample-01";
    existing.update(
        "INSERT INTO account (userid, email, firstname, lastname, addr1, city, state, zip, country, phone) "
            + "VALUES (?, 'review1@example.invalid', 'Demo', 'Reviewer 1', '-', '-', '-', '-', '-', '-')",
        sampleAuthor);
    existing.update("INSERT INTO product_review (productid, userid, rating, content) VALUES (?, ?, ?, ?)", "K9-BD-01",
        sampleAuthor, 1, "[시연용 리뷰] 이전 데이터");
    long previousSampleId = existing.queryForObject("SELECT reviewid FROM product_review WHERE userid = ?", Long.class,
        sampleAuthor);
    existing.update(
        "INSERT INTO review_evaluation (reviewid, metriccode, valuecode) VALUES (?, 'ACTIVITY_LEVEL', 'HIGH')",
        previousSampleId);
    existing.update("INSERT INTO JPETSTORE_BOOTSTRAP (VERSION) VALUES (1), (2)");
    existing.update("INSERT INTO pet_profile (product_id, animal_group) VALUES ('FI-SW-01', 'FISH')");
    ResourceDatabasePopulator catalogDetails = new ResourceDatabasePopulator(
        new ClassPathResource("database/pet-detail-evidence-schema.sql"),
        new ClassPathResource("database/pet-detail-catalog-seed.sql"));
    catalogDetails.setSqlScriptEncoding("UTF-8");
    catalogDetails.execute(existingDatabase);
    existing.update("INSERT INTO JPETSTORE_BOOTSTRAP (VERSION) VALUES (5)");
    existingDatabase.shutdown();

    int factCount;
    try (FileSystemXmlApplicationContext application = openApplication()) {
      assertThat(application.getBean(CatalogService.class).getProduct("K9-BD-01").getDescription())
          .isEqualTo("Preserved description");
      PetDetailService details = application.getBean(PetDetailService.class);
      PetDetail bulldog = details.getPetDetailByProductId("K9-BD-01").orElseThrow();
      assertThat(details.getPetProfileByProductId("K9-BD-01"))
          .hasValueSatisfying(profile -> assertThat(profile.getProductId()).isEqualTo("K9-BD-01"));
      assertThat(bulldog.getProfile().getBreedName()).isEqualTo("Bulldog");
      assertThat(bulldog.getFacts()).hasSize(3);
      assertThat(bulldog.getFacts()).noneMatch(fact -> "CARE_DIFFICULTY".equals(fact.getFactType()));
      assertThat(bulldog.getFacts()).filteredOn(fact -> "GROUP".equals(fact.getScopeLevel())).hasSize(1);
      PetFact caution = bulldog.getFacts().stream().filter(fact -> "breathing_heat".equals(fact.getFactKey()))
          .findFirst().orElseThrow();
      assertThat(caution.getScopeLevel()).isEqualTo("BREED");
      assertThat(caution.getSources()).hasSize(2).allSatisfy(source -> assertThat(source.getCheckedOn()).isNotNull());
      assertThat(details.getPetSourcesByProductId("K9-BD-01")).hasSize(3);
      assertThat(details.getPetDetailByProductId("MISSING")).isEmpty();
      assertThat(details.getPetDetailByProductId(null)).isEmpty();
      for (String productId : List.of("FI-SW-01", "FI-SW-02", "FI-FW-01", "FI-FW-02", "K9-PO-02", "K9-DL-01",
          "K9-CW-01", "RP-SN-01", "RP-LI-02", "AV-CB-01", "AV-SB-02")) {
        PetDetail detail = details.getPetDetailByProductId(productId).orElseThrow();
        assertThat(detail.getProfile()).isNotNull();
        List<PetFact> sourcedFacts = detail.getFacts().stream()
            .filter(fact -> "VERIFIED".equals(fact.getVerificationStatus())).collect(Collectors.toList());
        assertThat(sourcedFacts).hasSizeGreaterThanOrEqualTo(2).allSatisfy(fact -> {
          assertThat(fact.getSummaryText()).isNotBlank();
          assertThat(fact.getSources()).isNotEmpty()
              .allSatisfy(source -> assertThat(source.getSourceType()).isIn("OFFICIAL", "SECONDARY"));
        });
        assertThat(sourcedFacts).filteredOn(fact -> "catalog_characteristics".equals(fact.getFactKey())).singleElement()
            .satisfies(fact -> {
              assertThat(fact.getFactType()).isEqualTo("ACTIVITY");
              assertThat(fact.getRevisionNo()).isEqualTo(2);
            });
        assertThat(sourcedFacts)
            .anyMatch(fact -> "PRECAUTION".equals(fact.getFactType()) || "HEALTH_CARE".equals(fact.getFactType()));
      }
      for (String productId : List.of("FI-SW-01", "AV-CB-01")) {
        assertThat(details.getPetFactsByProductId(productId))
            .filteredOn(fact -> "ai_purchase_questions".equals(fact.getFactKey())).singleElement().satisfies(fact -> {
              assertThat(fact.getEvidenceStatus()).isEqualTo("UNVERIFIED");
              assertThat(fact.getVerificationStatus()).isEqualTo("UNKNOWN");
              assertThat(fact.getSummaryText()).isNull();
              assertThat(fact.getStatusNote()).contains("판매처에");
              assertThat(fact.getSources()).isEmpty();
            });
      }

      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      jdbc.update("INSERT INTO pet_fact (product_id, fact_key, fact_type, scope_level, scope_subject, revision_no, "
          + "verification_status) VALUES ('K9-BD-01', 'breathing_heat', 'PRECAUTION', 'BREED', 'Bulldog', 2, 'UNKNOWN')");
      factCount = jdbc.queryForObject("SELECT COUNT(*) FROM pet_fact", Integer.class);
    }

    try (FileSystemXmlApplicationContext application = openApplication()) {
      PetDetailService details = application.getBean(PetDetailService.class);
      assertThat(details.getPetProfileByProductId("FI-SW-01"))
          .hasValueSatisfying(profile -> assertThat(profile.getSpeciesScientificName()).isNull());
      assertThat(details.getPetFactsByProductId("FI-SW-01")).extracting(PetFact::getFactKey).containsExactlyInAnyOrder(
          "catalog_characteristics", "catalog_aquarium_care", "catalog_identity", "ai_purchase_questions");
      assertThat(details.getPetFactsByProductId("K9-BD-01"))
          .filteredOn(fact -> "breathing_heat".equals(fact.getFactKey())).singleElement().satisfies(fact -> {
            assertThat(fact.getRevisionNo()).isEqualTo(2);
            assertThat(fact.getVerificationStatus()).isEqualTo("UNKNOWN");
            assertThat(fact.getSources()).isEmpty();
          });
      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      assertThat(jdbc.queryForList("SELECT VERSION FROM JPETSTORE_BOOTSTRAP", Integer.class))
          .containsExactlyInAnyOrder(1, 2, 3, 4, 5, 6);
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM pet_profile", Integer.class)).isEqualTo(16);
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM pet_fact", Integer.class)).isEqualTo(factCount);
      assertThat(jdbc.queryForList(
          "SELECT fact_key FROM pet_fact WHERE fact_key = 'care_time' " + "OR fact_type = 'CARE_DIFFICULTY'",
          String.class)).isEmpty();
      assertThat(details.getPetDetailByProductId("K9-BD-01").orElseThrow().getFacts()).extracting(PetFact::getFactKey)
          .contains("exercise").doesNotContain("care_time", "care_difficulty");
      ReviewService reviews = application.getBean(ReviewService.class);
      assertThat(reviews.countReviews("K9-BD-01")).isEqualTo(3);
      assertThat(reviews.getReviewByProductAndUser("K9-BD-01", "j2ee")).satisfies(review -> {
        assertThat(review.getContent()).isEqualTo("기존 후기");
        assertThat(review.getDisplayUsername()).isEqualTo("j2ee");
      });
      assertThat(reviews.getReviewByProductAndUser("K9-BD-01", sampleAuthor)).satisfies(review -> {
        assertThat(review.getReviewId()).isEqualTo(previousSampleId);
        assertThat(review.getContent()).startsWith("집에서는 발밑에").doesNotContain("시연용 리뷰");
        assertThat(review.getDisplayUsername()).isEqualTo("소파옆감자");
        assertThat(review.getEvaluations())
            .filteredOn(evaluation -> "ACTIVITY_LEVEL".equals(evaluation.getMetricCode()))
            .extracting(ReviewEvaluation::getValueCode).containsExactly("LOW");
      });
    }
  }

  @Test
  void seedsDemoReviewsAutomaticallyAndPreservesThemAcrossRestarts() {
    try (FileSystemXmlApplicationContext application = openApplication()) {
      ReviewService reviews = application.getBean(ReviewService.class);
      CatalogService catalog = application.getBean(CatalogService.class);
      AccountService accounts = application.getBean(AccountService.class);
      List<Product> products = catalog.getCategoryList().stream()
          .flatMap(category -> catalog.getProductListByCategory(category.getCategoryId()).stream())
          .collect(Collectors.toList());
      assertThat(products).hasSize(16);
      List<String> displayNames = new ArrayList<>();
      for (Product product : products) {
        String productId = product.getProductId();
        boolean observationOnly = "FI-SW-02".equals(productId) || "RP-SN-01".equals(productId);
        Map<String, ReviewCriteria.Metric> metrics = ReviewCriteria.getAllMetrics(product.getCategoryId()).stream()
            .filter(metric -> !observationOnly || "EXPERIENCE_PERIOD".equals(metric.getCode()))
            .collect(Collectors.toMap(ReviewCriteria.Metric::getCode, metric -> metric));
        List<Review> seededReviews = reviews.getReviewsByProductId(productId);
        assertThat(seededReviews).hasSize(2).allSatisfy(review -> {
          assertThat(review.getContent()).isNotBlank().doesNotContain("시연용 리뷰");
          assertThat(review.getEvaluations()).extracting(ReviewEvaluation::getMetricCode)
              .containsExactlyInAnyOrderElementsOf(metrics.keySet());
          assertThat(review.getEvaluations())
              .allSatisfy(evaluation -> assertThat(metrics.get(evaluation.getMetricCode()).getOptions())
                  .containsKey(evaluation.getValueCode()));
          if (observationOnly) {
            assertThat(review.getEvaluations()).extracting(ReviewEvaluation::getValueCode)
                .containsExactly("NO_EXPERIENCE");
          }
          assertThat(reviews.hasPurchased(productId, review.getUsername())).isFalse();
          assertThat(accounts.getAccount(review.getUsername(), "anything")).isNull();
          assertThat(review.getDisplayUsername()).as("display name for %s", productId).isNotBlank()
              .isNotEqualTo(review.getUsername());
        });
        seededReviews.forEach(review -> displayNames.add(review.getDisplayUsername()));
      }
      assertThat(displayNames).hasSize(32).doesNotHaveDuplicates();
    }

    try (FileSystemXmlApplicationContext application = openApplication()) {
      JdbcTemplate jdbc = new JdbcTemplate(application.getBean(DataSource.class));
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM product_review", Integer.class)).isEqualTo(32);
      assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM review_evaluation", Integer.class)).isEqualTo(172);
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
    application.getEnvironment().getPropertySources()
        .addFirst(new MapPropertySource("testDatabase", Map.of("JPETSTORE_DB_DIR", databaseDirectory.toString())));
    application.setConfigLocation("file:src/main/webapp/WEB-INF/applicationContext.xml");
    application.refresh();
    return application;
  }
}
