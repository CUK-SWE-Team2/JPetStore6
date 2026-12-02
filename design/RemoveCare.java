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
import java.sql.*;
import java.nio.file.*;
import java.util.*;
class RemoveCare {
  static final String TARGET="(fact_key='care_time' OR fact_type='CARE_DIFFICULTY')";
  static final String[] COLS={"CARE_MIN_MINUTES","CARE_MAX_MINUTES","CARE_PERIOD","RUBRIC_CODE","RUBRIC_VERSION"};
  static long n(Statement s,String q)throws SQLException {
    try(var r=s.executeQuery(q)){r.next();return r.getLong(1);}
  }
  static List<Long> snapshot(Statement s)throws SQLException {
    List<Long> out=new ArrayList<>();
    for(String table:List.of("PRODUCT","CATEGORY","ITEM","PET_PROFILE","PRODUCT_REVIEW","REVIEW_EVALUATION","PET_FACT","PET_FACT_SOURCE","SOURCE_REFERENCE","PET_DIFFICULTY_RUBRIC"))
      out.add(n(s,"SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA='PUBLIC' AND TABLE_NAME='" + table + "'")==0 ? -1L : n(s,"SELECT COUNT(*) FROM "+table));
    return out;
  }
  static void ok(boolean condition,String message)throws SQLException {if(!condition)throw new SQLException(message);}
  static boolean hasColumn(Statement s, String column) throws SQLException {
    return n(s, "SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='PUBLIC' "
        + "AND TABLE_NAME='PET_FACT' AND COLUMN_NAME='" + column + "'") == 1;
  }

  static boolean hasConstraint(Statement s, String constraint) throws SQLException {
    return n(s, "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA='PUBLIC' "
        + "AND TABLE_NAME='PET_FACT' AND CONSTRAINT_NAME='" + constraint + "'") == 1;
  }

  public static void main(String[] args)throws Exception {
    if (args.length != 2 || !Set.of("preview", "apply", "check").contains(args[0])) {
      throw new IllegalArgumentException("Usage: RemoveCare.java preview|apply|check <absolute database directory>");
    }
    ok(Path.of(args[1]).isAbsolute(), "Use an absolute database directory");
    var url="jdbc:hsqldb:file:"+Path.of(args[1]).toAbsolutePath().resolve("jpetstore")+";ifexists=true";
    try(var c=DriverManager.getConnection(url,"sa",""); var s=c.createStatement()){
      try{
        var before=snapshot(s);
        long total=n(s,"SELECT COUNT(*) FROM pet_fact WHERE "+TARGET);
        long links=n(s,"SELECT COUNT(*) FROM pet_fact_source WHERE fact_id IN (SELECT fact_id FROM pet_fact WHERE "+TARGET+")");
        System.out.println("PRODUCT CATEGORY ITEM PROFILE REVIEW REVIEW_EVAL FACT LINK SOURCE RUBRIC "+before);
        System.out.println("Target facts="+total+"; links="+links);
        if (args[0].equals("preview")) return;
        if(args[0].equals("check")){
          ok(total==0,"Target rows remain");
          for(String col:COLS)ok(n(s,"SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='PUBLIC' AND TABLE_NAME='PET_FACT' AND COLUMN_NAME='"+col+"'")==0,"Column remains: "+col);
          return;
        }
        for (String column : COLS) {
          if (hasColumn(s, column)) {
            ok(n(s, "SELECT COUNT(*) FROM pet_fact WHERE NOT " + TARGET + " AND " + column + " IS NOT NULL") == 0,
                "A non-target fact uses " + column);
          }
        }
        ok(n(s,"SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA='PUBLIC' AND TABLE_NAME='PET_CARE_ASSESSMENT'")==0,
            "Unexpected assessment references");
        boolean hasRubric = before.get(9) >= 0;
        if (hasRubric) {
          ok(before.get(9) == n(s, "SELECT COUNT(*) FROM pet_difficulty_rubric WHERE rubric_code='CARE_SAFETY' AND rubric_version=1"),
              "Additional rubric data requires separate review");
        }
        c.setAutoCommit(false);
        long rubric=0;
        try{
          ok(s.executeUpdate("DELETE FROM pet_fact_source WHERE fact_id IN (SELECT fact_id FROM pet_fact WHERE "+TARGET+")")==links,"Link count changed");
          ok(s.executeUpdate("DELETE FROM pet_fact WHERE "+TARGET)==total,"Fact count changed");
          if (hasRubric) {
            rubric = s.executeUpdate("DELETE FROM pet_difficulty_rubric WHERE rubric_code='CARE_SAFETY' AND rubric_version=1");
          }
          var after=snapshot(s);
          for(int i=0;i<6;i++)ok(before.get(i).equals(after.get(i)),"Unrelated row totals changed");
          ok(after.get(6)==before.get(6)-total && after.get(7)==before.get(7)-links && after.get(8)==before.get(8) && after.get(9)==before.get(9)-rubric,"Unexpected deletion");
          ok(n(s,"SELECT COUNT(*) FROM pet_fact_source x LEFT JOIN pet_fact f ON x.fact_id=f.fact_id LEFT JOIN source_reference r ON r.source_id=x.source_id WHERE f.fact_id IS NULL OR r.source_id IS NULL")==0,"Orphan fact/source links");
          c.commit();
          System.out.println("Deleted facts="+total+" links="+links+" rubric rows="+rubric);
        }catch(Exception failure){c.rollback();throw failure;}
        c.setAutoCommit(true);
        for (String constraint : List.of("CK_PET_FACT_RUBRIC", "FK_PET_FACT_RUBRIC")) {
          if (hasConstraint(s, constraint)) {
            s.execute("ALTER TABLE pet_fact DROP CONSTRAINT " + constraint);
          }
        }
        for (String col : COLS) {
          if (hasColumn(s, col)) {
            s.execute("ALTER TABLE pet_fact DROP COLUMN " + col + " CASCADE");
          }
        }
        if (!hasConstraint(s, "CK_PET_FACT_RETIRED_KEY")) {
          s.execute("ALTER TABLE pet_fact ADD CONSTRAINT ck_pet_fact_retired_key CHECK (fact_key <> 'care_time')");
        }
        // Install the stricter constraint before removing the legacy constraint.
        if (!hasConstraint(s, "CK_PET_FACT_CURRENT_TYPE")) {
          s.execute("ALTER TABLE pet_fact ADD CONSTRAINT ck_pet_fact_current_type CHECK (fact_type IN "
              + "('TEMPERAMENT','ACTIVITY','LIFESPAN','HUSBANDRY','HEALTH_CARE','PRECAUTION'))");
        }
        if (hasConstraint(s, "CK_PET_FACT_TYPE")) {
          s.execute("ALTER TABLE pet_fact DROP CONSTRAINT ck_pet_fact_type");
        }
      }finally{s.execute("SHUTDOWN");}
    }
  }
}
