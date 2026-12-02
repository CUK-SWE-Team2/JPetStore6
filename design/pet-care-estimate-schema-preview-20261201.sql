-- HSQLDB 2.7.4 schema preview. Apply only after team review and DB approval.
-- One assessment per immutable pet_fact revision. Evidence URLs use pet_fact_source.
-- There are no INSERTs in this preview because no new estimate met the evidence criteria.
CREATE TABLE IF NOT EXISTS pet_care_assessment (
    fact_id BIGINT NOT NULL,
    estimate_method VARCHAR(32) NOT NULL,
    evidence_count INTEGER NOT NULL,
    confidence_level VARCHAR(12) NOT NULL,
    difficulty_score DECIMAL(3,2),
    final_difficulty VARCHAR(12),
    assessment_notes VARCHAR(4000) NOT NULL,
    estimated_at DATE NOT NULL,
    CONSTRAINT pk_pet_care_assessment PRIMARY KEY (fact_id),
    CONSTRAINT fk_pet_care_assessment_fact FOREIGN KEY (fact_id) REFERENCES pet_fact (fact_id),
    CONSTRAINT ck_pet_care_assessment_method CHECK (estimate_method IN
        ('OWNER_OBSERVATION_RANGE','OWNER_SURVEY','ACTIVITY_SUM','TEAM_RUBRIC')),
    CONSTRAINT ck_pet_care_assessment_count CHECK (evidence_count >= 0),
    CONSTRAINT ck_pet_care_assessment_conf CHECK (confidence_level IN
        ('HIGH','MEDIUM','LOW','UNSUPPORTED')),
    CONSTRAINT ck_pet_care_assessment_score CHECK
        (difficulty_score IS NULL OR difficulty_score BETWEEN 1 AND 5),
    CONSTRAINT ck_pet_care_assessment_grade CHECK (final_difficulty IN
        ('EASY','MODERATE','HARD','UNASSESSED')),
    CONSTRAINT ck_pet_care_assessment_grade_kind CHECK
        ((estimate_method = 'TEAM_RUBRIC' AND final_difficulty IS NOT NULL)
          OR (estimate_method <> 'TEAM_RUBRIC' AND final_difficulty IS NULL AND difficulty_score IS NULL))
);
