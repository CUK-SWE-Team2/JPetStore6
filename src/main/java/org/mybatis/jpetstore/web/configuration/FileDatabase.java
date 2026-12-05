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

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import org.hsqldb.jdbc.JDBCDriver;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.datasource.SimpleDriverDataSource;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;

/**
 * Manages the file database for one application context.
 */
public class FileDatabase extends SimpleDriverDataSource {

  public FileDatabase(String databaseDirectory) throws IOException {
    Path directory = databaseDirectory.trim().isEmpty() ? Path.of(System.getProperty("user.home"), ".jpetstore", "data")
        : Path.of(databaseDirectory);
    if (!directory.isAbsolute() || directory.toString().contains(";")) {
      throw new IllegalArgumentException("JPETSTORE_DB_DIR must be an absolute directory without a semicolon");
    }
    directory = directory.normalize();
    Files.createDirectories(directory);
    setDriverClass(JDBCDriver.class);
    setUrl("jdbc:hsqldb:file:" + directory.toRealPath().resolve("jpetstore"));
    setUsername("sa");
    setPassword("");
  }

  public void initialize() throws SQLException {
    try (Connection connection = getConnection()) {
      try {
        if (!hasTable(connection, "JPETSTORE_BOOTSTRAP")) {
          initializeCatalog(connection);
        }
        migratePetDetails(connection);
        // Existing catalogs can predate review tables. DDL is safe to rerun before the seed.
        new ResourceDatabasePopulator(new ClassPathResource("database/review-schema-migration.sql"))
            .populate(connection);
        new ResourceDatabasePopulator(new ClassPathResource("database/recommendation-history-schema.sql"))
            .populate(connection);
        // Version 3 also refreshes sample reviews in databases that ran the smaller version 2 seed.
        if (!hasMigration(connection, 3)) {
          applySeed(connection, "database/demo-review-seed.sql", 3);
        }
        if (!hasMigration(connection, 4)) {
          applySeed(connection, "database/catalog-photo-update.sql", 4);
        }
      } catch (RuntimeException | SQLException failure) {
        try {
          shutdown(connection);
        } catch (SQLException shutdownFailure) {
          failure.addSuppressed(shutdownFailure);
        }
        throw failure;
      }
    }
  }

  private void initializeCatalog(Connection connection) throws SQLException {
    if (hasTable(connection, "%")) {
      throw new SQLException("JPetStore database has tables but its initial setup is incomplete. "
          + "Inspect or restore the database before restarting: " + getUrl());
    }
    ResourceDatabasePopulator bootstrap = new ResourceDatabasePopulator(
        new ClassPathResource("database/jpetstore-hsqldb-schema.sql"),
        new ClassPathResource("database/jpetstore-hsqldb-dataload.sql"));
    bootstrap.setSqlScriptEncoding("UTF-8");
    bootstrap.populate(connection);
    try (Statement statement = connection.createStatement()) {
      statement.execute("CREATE TABLE JPETSTORE_BOOTSTRAP (VERSION INT NOT NULL PRIMARY KEY)");
    }
  }

  private void migratePetDetails(Connection connection) throws SQLException {
    if (!hasMigration(connection, 1)) {
      // HSQLDB commits DDL independently. Keep it retryable and commit the seed and version together.
      new ResourceDatabasePopulator(new ClassPathResource("database/pet-detail-schema.sql")).populate(connection);
      applySeed(connection, "database/pet-detail-pilot-seed.sql", 1);
    }
    if (!hasMigration(connection, 5)) {
      new ResourceDatabasePopulator(new ClassPathResource("database/pet-detail-evidence-schema.sql"))
          .populate(connection);
      applySeed(connection, "database/pet-detail-catalog-seed.sql", 5);
    }
    if (!hasMigration(connection, 6)) {
      applySeed(connection, "database/pet-detail-catalog-activity-seed.sql", 6);
    }
  }

  private boolean hasMigration(Connection connection, int version) throws SQLException {
    try (Statement statement = connection.createStatement(); ResultSet versions = statement
        .executeQuery("SELECT VERSION FROM JPETSTORE_BOOTSTRAP WHERE VERSION = " + version)) {
      return versions.next();
    }
  }

  private void applySeed(Connection connection, String resource, int version) throws SQLException {
    boolean autoCommit = connection.getAutoCommit();
    try (Statement statement = connection.createStatement()) {
      connection.setAutoCommit(false);
      try {
        ResourceDatabasePopulator seed = new ResourceDatabasePopulator(new ClassPathResource(resource));
        seed.setSqlScriptEncoding("UTF-8");
        seed.populate(connection);
        statement.executeUpdate("INSERT INTO JPETSTORE_BOOTSTRAP (VERSION) VALUES (" + version + ")");
        connection.commit();
      } catch (RuntimeException | SQLException failure) {
        try {
          connection.rollback();
        } catch (SQLException rollbackFailure) {
          failure.addSuppressed(rollbackFailure);
        }
        throw failure;
      }
    }
    connection.setAutoCommit(autoCommit);
  }

  private boolean hasTable(Connection connection, String tablePattern) throws SQLException {
    try (
        ResultSet tables = connection.getMetaData().getTables(null, "PUBLIC", tablePattern, new String[] { "TABLE" })) {
      return tables.next();
    }
  }

  public void shutdown() throws SQLException {
    try (Connection connection = getConnection()) {
      shutdown(connection);
    }
  }

  private void shutdown(Connection connection) throws SQLException {
    try (Statement statement = connection.createStatement()) {
      statement.execute("SHUTDOWN");
    }
  }
}
