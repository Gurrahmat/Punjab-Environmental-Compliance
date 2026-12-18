-- Punjab Industrial Environmental Compliance and Public Hearing Management System
-- Reconstructed from the Phase 3 and final revised SQL reports.
-- Fresh installation only: stops if database already exists when run without --force.
-- No DROP TABLE, no rollback, no intentional error tests.

CREATE DATABASE Punjab_Environmental_Compliance;
USE Punjab_Environmental_Compliance;

CREATE TABLE COMPANY (
       Company_ID BIGINT PRIMARY KEY,
       Company_Name VARCHAR(200) NOT NULL,
       Registration_Number VARCHAR(50) NOT NULL UNIQUE,
       Contact_Email VARCHAR(150),
       Contact_Phone VARCHAR(20),
       Registered_Address VARCHAR(255)
    ) ENGINE=InnoDB;

CREATE TABLE INDUSTRY_CATEGORY (
       Category_ID BIGINT PRIMARY KEY,
       Category_Name VARCHAR(30) NOT NULL UNIQUE,
       Category_Description VARCHAR(255),
       Pollution_Risk_Level VARCHAR(30) NOT NULL,
       CONSTRAINT chk_category_name CHECK (Category_Name IN ('Red','Orange','Green'))
    ) ENGINE=InnoDB;

CREATE TABLE INDUSTRIAL_PROJECT (
       Project_ID BIGINT PRIMARY KEY,
       Company_ID BIGINT NOT NULL,
   Category_ID BIGINT NOT NULL,
   Project_Name VARCHAR(200) NOT NULL,
   Proposed_Employee_Count INT UNSIGNED,
   Project_Type VARCHAR(100),
   Investment_Value DECIMAL(18,2),
   Proposed_Capacity VARCHAR(100),
   Project_Status VARCHAR(50),
   Application_Date DATE,
   CONSTRAINT fk_project_company FOREIGN KEY (Company_ID) REFERENCES COMPANY(Company_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_project_category FOREIGN KEY (Category_ID) REFERENCES INDUSTRY_CATEGORY(Category_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_project_status CHECK (Project_Status IN
       ('Proposed','Under Review','Approved','Rejected','Operational','Closed')),
   CONSTRAINT chk_investment CHECK (Investment_Value IS NULL OR Investment_Value >= 0)
) ENGINE=InnoDB;

CREATE TABLE EIR_REPORT (
   EIR_Report_ID BIGINT PRIMARY KEY,
   Project_ID BIGINT NOT NULL,
   Report_Title VARCHAR(200),
   Submission_Date DATE,
   Prepared_By VARCHAR(150),
   Report_Version VARCHAR(30) NOT NULL,
   Environmental_Impact_Findings TEXT,
   Mitigation_Measures TEXT,
   Report_Status VARCHAR(50),
   Report_File_Reference VARCHAR(255),
   CONSTRAINT fk_eir_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT uq_eir_version UNIQUE (Project_ID, Report_Version),
   CONSTRAINT chk_eir_status CHECK (Report_Status IN ('Submitted','Under Review','Approved','Rejected'))
) ENGINE=InnoDB;

CREATE TABLE REGULATION (
   Regulation_ID BIGINT PRIMARY KEY,
   Regulation_Name VARCHAR(150) NOT NULL,
   Regulation_Type VARCHAR(80),
   Issuing_Authority VARCHAR(150),
   Effective_Date DATE,
   Description TEXT
) ENGINE=InnoDB;

CREATE TABLE PROJECT_REGULATION (
   Project_ID BIGINT NOT NULL,
   Regulation_ID BIGINT NOT NULL,
   Applicability_Basis TEXT,
   Applicable_From DATE,
   Compliance_Requirement TEXT,
   PRIMARY KEY (Project_ID, Regulation_ID),
   CONSTRAINT fk_pr_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_pr_regulation FOREIGN KEY (Regulation_ID) REFERENCES REGULATION(Regulation_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PUBLIC_HEARING (
   Hearing_ID BIGINT PRIMARY KEY,
   Project_ID BIGINT NOT NULL,
   Hearing_Date DATE,
   Hearing_Location VARCHAR(255),
   Hearing_Status VARCHAR(50),
   Notice_Date DATE,
   Proceedings_Reference VARCHAR(255),
   CONSTRAINT fk_hearing_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_hearing_status CHECK (Hearing_Status IN ('Scheduled','Completed','Cancelled','Postponed')),
   CONSTRAINT chk_notice_date CHECK (Notice_Date IS NULL OR Hearing_Date IS NULL OR Notice_Date <= Hearing_Date)
) ENGINE=InnoDB;

CREATE TABLE STAKEHOLDER (
   Stakeholder_ID BIGINT PRIMARY KEY,
   Stakeholder_Name VARCHAR(200) NOT NULL,
   Stakeholder_Type VARCHAR(80),
   Contact_Details VARCHAR(255),
   Address VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE HEARING_PARTICIPATION (
   Stakeholder_ID BIGINT NOT NULL,
   Hearing_ID BIGINT NOT NULL,
   Participation_Role VARCHAR(100),
   Attendance_Status VARCHAR(30),
   Participation_Date DATE,
   PRIMARY KEY (Stakeholder_ID, Hearing_ID),
   CONSTRAINT fk_hp_stakeholder FOREIGN KEY (Stakeholder_ID) REFERENCES STAKEHOLDER(Stakeholder_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_hp_hearing FOREIGN KEY (Hearing_ID) REFERENCES PUBLIC_HEARING(Hearing_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_attendance CHECK (Attendance_Status IN ('Scheduled','Present','Absent'))
) ENGINE=InnoDB;

CREATE TABLE PUBLIC_CONCERN (
   Concern_ID BIGINT PRIMARY KEY,
   Stakeholder_ID BIGINT NOT NULL,
   Hearing_ID BIGINT NOT NULL,
   Concern_Text TEXT,
   Concern_Type VARCHAR(100),
   Submission_Date DATE,
   Concern_Status VARCHAR(50),
   CONSTRAINT fk_concern_stakeholder FOREIGN KEY (Stakeholder_ID) REFERENCES STAKEHOLDER(Stakeholder_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_concern_hearing FOREIGN KEY (Hearing_ID) REFERENCES PUBLIC_HEARING(Hearing_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_concern_status CHECK (Concern_Status IN ('Open','Under Review','Responded','Closed'))
) ENGINE=InnoDB;

CREATE TABLE RESPONSE_COMMITMENT (
   Response_ID BIGINT PRIMARY KEY,
   Concern_ID BIGINT NOT NULL,
   Response_Text TEXT,
   Response_Date DATE,
   Commitment_Details TEXT,
   Response_Status VARCHAR(50),
   CONSTRAINT fk_response_concern FOREIGN KEY (Concern_ID) REFERENCES PUBLIC_CONCERN(Concern_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_response_status CHECK (Response_Status IN ('Committed','Implemented','Pending','Rejected'))
) ENGINE=InnoDB;

CREATE TABLE CONSENT_APPLICATION (
   Application_ID BIGINT PRIMARY KEY,
   Project_ID BIGINT NOT NULL,
   Application_Type VARCHAR(100),
   Application_Date DATE,
   Consent_For VARCHAR(100),
   Application_Status VARCHAR(50),
   Decision_Date DATE,
   Decision_Remarks TEXT,
   CONSTRAINT fk_application_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_app_status CHECK (Application_Status IN ('Submitted','Under Review','Approved','Rejected','Returned')),
   CONSTRAINT chk_decision_date CHECK (Decision_Date IS NULL OR Decision_Date >= Application_Date)
) ENGINE=InnoDB;

CREATE TABLE ENVIRONMENTAL_INSPECTION (
   Inspection_ID BIGINT PRIMARY KEY,
   Project_ID BIGINT NOT NULL,
   Inspection_Date DATE,
   Inspection_Type VARCHAR(100),
   Officer_Name VARCHAR(150),
   Findings TEXT,
   Inspection_Status VARCHAR(50),
   CONSTRAINT fk_inspection_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT chk_inspection_status CHECK (Inspection_Status IN ('Scheduled','Completed','Cancelled'))
) ENGINE=InnoDB;

CREATE TABLE COMPLIANCE_REPORT (
   Compliance_ID BIGINT PRIMARY KEY,
   Project_ID BIGINT NOT NULL,
   Submission_Date DATE,
   Compliance_Period VARCHAR(100),
   Compliance_Status VARCHAR(50),
   Non_Compliance_Details TEXT,
   Corrective_Action TEXT,
   Report_Reference VARCHAR(255),
   CONSTRAINT fk_compliance_project FOREIGN KEY (Project_ID) REFERENCES INDUSTRIAL_PROJECT(Project_ID)
       ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT uq_compliance_period UNIQUE (Project_ID, Compliance_Period),
   CONSTRAINT chk_compliance_status CHECK (Compliance_Status IN ('Compliant','Partially Compliant','Non-Compliant'))
) ENGINE=InnoDB;

-- PHASE 2 SAMPLE DATA: IDs, names, dates and values retained.
INSERT INTO COMPANY
(Company_ID, Company_Name, Registration_Number, Contact_Email, Contact_Phone, Registered_Address)
VALUES
(1,'Punjab Green Industries Pvt Ltd','PGB-001','contact@pgi.example','9876543210','Ludhiana, Punjab'),
(2,'Malwa Agro Chemicals Ltd','MAC-002','info@mac.example','9876501234','Bathinda, Punjab');
  INSERT INTO INDUSTRY_CATEGORY
  (Category_ID, Category_Name, Category_Description, Pollution_Risk_Level)
  VALUES
  (1,'Red','High pollution potential industry','High'),
  (2,'Orange','Moderate pollution potential industry','Medium'),
  (3,'Green','Low pollution potential industry','Low');

  INSERT INTO REGULATION
  (Regulation_ID, Regulation_Name, Regulation_Type, Issuing_Authority, Effective_Date, Description)
  VALUES
  (1,'Water Act','Act','Government Authority','1974-03-23','Regulation related to water pollution.'),
  (2,'Air Act','Act','Government Authority','1981-03-29','Regulation related to air pollution.');

  INSERT INTO STAKEHOLDER
  (Stakeholder_ID, Stakeholder_Name, Stakeholder_Type, Contact_Details, Address)
  VALUES
  (1,'Local Residents Association','Community','9876500000','Ludhiana, Punjab'),
  (2,'Environmental NGO','NGO','9876511111','Bathinda, Punjab');

  INSERT INTO INDUSTRIAL_PROJECT
  (Project_ID, Company_ID, Category_ID, Project_Name, Proposed_Employee_Count,
  Project_Type, Investment_Value, Proposed_Capacity, Project_Status, Application_Date)
  VALUES
  (1,1,1,'Punjab Industrial Manufacturing Project',250,'Manufacturing',125000000.00,'10000 units/year','Under Review','2026-08-01'),
  (2,2,2,'Malwa Agro Processing Project',120,'Agro Processing',65000000.00,'5000 tonnes/year','Proposed','2026-08-10');

  INSERT INTO EIR_REPORT
  (EIR_Report_ID, Project_ID, Report_Title, Submission_Date, Prepared_By, Report_Version,
  Environmental_Impact_Findings, Mitigation_Measures, Report_Status, Report_File_Reference)
  VALUES
  (1,1,'Environmental Impact Report - Project 1','2026-08-05','Environmental Consultant','1.0','Potential air and water impacts identified.','Waste treatment and emission-control measures proposed.','Submitted','EIR-P1-V1'),
  (2,1,'Environmental Impact Report - Project 1','2026-08-18','Environmental Consultant','2.0','Updated assessment of air and water impacts.','Additional monitoring and treatment measures proposed.','Under Review','EIR-P1-V2'),
  (3,2,'Environmental Impact Report - Project 2','2026-08-15','Environmental Consultant','1.0','Moderate environmental impacts identified.','Waste management and monitoring measures proposed.','Submitted','EIR-P2-V1');

  INSERT INTO PROJECT_REGULATION
  (Project_ID, Regulation_ID, Applicability_Basis, Applicable_From, Compliance_Requirement)
  VALUES
  (1,1,'Project falls under applicable water pollution regulation','2026-08-01','Maintain required water-quality standards.'),
  (1,2,'Project falls under applicable air pollution regulation','2026-08-01','Maintain required air-emission standards.'),
  (2,1,'Water-related activities require compliance','2026-08-10','Maintain required water-quality standards.');

  INSERT INTO PUBLIC_HEARING
  (Hearing_ID, Project_ID, Hearing_Date, Hearing_Location, Hearing_Status, Notice_Date, Proceedings_Reference)
  VALUES
  (1,1,'2026-08-20','District Public Hearing Hall','Completed','2026-08-05','PH-P1-2026'),
  (2,2,'2026-09-05','District Community Centre','Scheduled','2026-08-20','PH-P2-2026');

  INSERT INTO HEARING_PARTICIPATION
  (Stakeholder_ID, Hearing_ID, Participation_Role, Attendance_Status, Participation_Date)
  VALUES
  (1,1,'Community Representative','Present','2026-08-20'),
  (2,1,'NGO Representative','Present','2026-08-20'),
  (2,2,'NGO Representative','Scheduled','2026-09-05');

  INSERT INTO PUBLIC_CONCERN
  (Concern_ID, Stakeholder_ID, Hearing_ID, Concern_Text, Concern_Type, Submission_Date, Concern_Status)
  VALUES
  (1,1,1,'Concern regarding air emissions and local water quality.','Pollution','2026-08-20','Responded'),
  (2,2,1,'Concern regarding waste disposal and monitoring.','Waste Management','2026-08-20','Open');

  INSERT INTO RESPONSE_COMMITMENT
  (Response_ID, Concern_ID, Response_Text, Response_Date, Commitment_Details, Response_Status)
  VALUES
  (1,1,'Emission-control and water-treatment measures will be implemented.','2026-08-21','Periodic environmental monitoring will be carried out.','Committed'),
  (2,2,'Waste handling procedures will be reviewed.','2026-08-22','Monitoring records will be maintained and submitted.','Pending');

  INSERT INTO CONSENT_APPLICATION
  (Application_ID, Project_ID, Application_Type, Application_Date, Consent_For, Application_Status, Decision_Date, Decision_Remarks)
  VALUES
  (1,1,'Consent to Establish','2026-08-02','Establishment','Under Review',NULL,NULL),
  (2,2,'Consent to Establish','2026-08-11','Establishment','Submitted',NULL,NULL);

  INSERT INTO ENVIRONMENTAL_INSPECTION
  (Inspection_ID, Project_ID, Inspection_Date, Inspection_Type, Officer_Name, Findings, Inspection_Status)
  VALUES
  (1,1,'2026-09-10','Routine Inspection','Environmental Officer','Initial compliance findings recorded.','Completed'),
  (2,2,'2026-09-15','Pre-Approval Inspection','Environmental Officer','Inspection scheduled before approval.','Scheduled');
  INSERT INTO COMPLIANCE_REPORT
  (Compliance_ID, Project_ID, Submission_Date, Compliance_Period, Compliance_Status, Non_Compliance_Details, Corrective_Action,
Report_Reference)
  VALUES
  (1,1,'2026-09-30','September 2026','Compliant',NULL,'Continue periodic monitoring.','CR-P1-SEP2026'),
  (2,2,'2026-09-30','September 2026','Partially Compliant','Minor waste-record deficiencies noted.','Update waste records and strengthen monitoring.','CR-P2-SEP2026');

-- Stored programs and triggers

DELIMITER //
  CREATE PROCEDURE list_industrial_projects()
  BEGIN
      DECLARE done INT DEFAULT 0;
      DECLARE p_name VARCHAR(200);
      DECLARE project_list LONGTEXT DEFAULT '';
      DECLARE project_cursor CURSOR FOR
          SELECT Project_Name FROM INDUSTRIAL_PROJECT
          ORDER BY Project_ID;
      DECLARE CONTINUE HANDLER FOR NOT FOUND
          SET done = 1;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
          RESIGNAL;
      OPEN project_cursor;
      read_loop: LOOP
          FETCH project_cursor INTO p_name;
          IF done = 1 THEN
               LEAVE read_loop;
          END IF;
          IF project_list = '' THEN
               SET project_list = p_name;
          ELSE
               SET project_list =
                   CONCAT(project_list, ', ', p_name);
          END IF;
      END LOOP;
      CLOSE project_cursor;
      SELECT project_list AS Industrial_Projects;
  END //
  DELIMITER ;

DELIMITER //
  CREATE PROCEDURE calculate_total_investment()
  BEGIN
      DECLARE done INT DEFAULT 0;
      DECLARE investment DECIMAL(18,2);
      DECLARE total DECIMAL(30,2) DEFAULT 0;
      DECLARE investment_cursor CURSOR FOR
          SELECT Investment_Value FROM INDUSTRIAL_PROJECT
          ORDER BY Project_ID;
      DECLARE CONTINUE HANDLER FOR NOT FOUND
          SET done = 1;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
          RESIGNAL;
      OPEN investment_cursor;
      read_loop: LOOP
          FETCH investment_cursor INTO investment;
          IF done = 1 THEN
               LEAVE read_loop;
          END IF;
          SET total = total + IFNULL(investment, 0);
      END LOOP;
      CLOSE investment_cursor;
      SELECT total AS Total_Investment;
  END //
  DELIMITER ;

DELIMITER //
  CREATE PROCEDURE update_project_status(
      IN p_id BIGINT,
      IN new_status VARCHAR(50),
      OUT result VARCHAR(100)
  )
  BEGIN
      DECLARE project_count INT;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
           SET result = 'Project update failed';
           RESIGNAL;
      END;
      SELECT COUNT(*) INTO project_count
      FROM INDUSTRIAL_PROJECT WHERE Project_ID = p_id;
      IF project_count = 0 THEN
           SIGNAL SQLSTATE '45000'
           SET MESSAGE_TEXT = 'Project does not exist';
      END IF;
      IF new_status IS NULL OR new_status NOT IN
           ('Proposed','Under Review','Approved',
            'Rejected','Operational','Closed') THEN
           SIGNAL SQLSTATE '45000'
           SET MESSAGE_TEXT = 'Invalid project status';
      END IF;
      UPDATE INDUSTRIAL_PROJECT
      SET Project_Status = new_status
      WHERE Project_ID = p_id;
      SET result = 'Project status updated successfully';
  END //
  DELIMITER ;

DELIMITER //
  CREATE PROCEDURE get_hearing_summary(
      IN h_id BIGINT,
      OUT total_present INT,
      OUT total_concerns INT
  )
  BEGIN
      DECLARE hearing_count INT;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
           SET total_present = NULL;
           SET total_concerns = NULL;
           RESIGNAL;
      END;
      SELECT COUNT(*) INTO hearing_count
      FROM PUBLIC_HEARING WHERE Hearing_ID = h_id;
      IF hearing_count = 0 THEN
           SIGNAL SQLSTATE '45000'
           SET MESSAGE_TEXT = 'Public hearing does not exist';
      END IF;
      SELECT COUNT(*) INTO total_present
      FROM HEARING_PARTICIPATION
      WHERE Hearing_ID = h_id
         AND Attendance_Status = 'Present';
      SELECT COUNT(*) INTO total_concerns
      FROM PUBLIC_CONCERN WHERE Hearing_ID = h_id;
  END //
  DELIMITER ;

DELIMITER //
  CREATE FUNCTION count_project_concerns(p_id BIGINT)
  RETURNS BIGINT
  NOT DETERMINISTIC
  READS SQL DATA
  BEGIN
      DECLARE total BIGINT DEFAULT 0;
      DECLARE project_count INT;
      SELECT COUNT(*) INTO project_count
      FROM INDUSTRIAL_PROJECT WHERE Project_ID = p_id;
      IF project_count = 0 THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Invalid project ID';
      END IF;
      SELECT COUNT(*) INTO total
      FROM PUBLIC_CONCERN pc
      JOIN PUBLIC_HEARING ph
          ON pc.Hearing_ID = ph.Hearing_ID
      WHERE ph.Project_ID = p_id;
      RETURN total;
  END //
  DELIMITER ;

DELIMITER //
  CREATE FUNCTION calculate_notice_days(h_id BIGINT)
  RETURNS INT
  NOT DETERMINISTIC
  READS SQL DATA
  BEGIN
      DECLARE notice DATE;
      DECLARE hearing DATE;
      DECLARE hearing_count INT;
      SELECT COUNT(*), MAX(Notice_Date), MAX(Hearing_Date)
      INTO hearing_count, notice, hearing
      FROM PUBLIC_HEARING WHERE Hearing_ID = h_id;
      IF hearing_count = 0 THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Invalid hearing ID';
      END IF;
      IF notice IS NULL OR hearing IS NULL THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Hearing or notice date is missing';
      END IF;
      IF notice > hearing THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Invalid hearing dates';
      END IF;
      RETURN DATEDIFF(hearing, notice);
  END //
  DELIMITER ;

DELIMITER //
  CREATE TRIGGER validate_hearing_dates
  BEFORE INSERT ON PUBLIC_HEARING
  FOR EACH ROW
  BEGIN
      IF NEW.Hearing_Status = 'Scheduled'
         AND (NEW.Notice_Date IS NULL
               OR NEW.Hearing_Date IS NULL) THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT =
               'Scheduled hearings require both dates';
      END IF;
      IF NEW.Notice_Date > NEW.Hearing_Date THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT =
               'Notice date cannot be after hearing date';
      END IF;
  END //
  DELIMITER ;

DELIMITER //
  CREATE TRIGGER validate_project_investment
  BEFORE UPDATE ON INDUSTRIAL_PROJECT
  FOR EACH ROW
  BEGIN
      IF NOT (NEW.Investment_Value <=> OLD.Investment_Value)
         AND NEW.Investment_Value < 0 THEN
          SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT =
               'Investment value cannot be negative';
      END IF;
  END //
  DELIMITER ;

-- Verify installation
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW FUNCTION STATUS WHERE Db = DATABASE();
SHOW TRIGGERS;
CALL list_industrial_projects();
CALL calculate_total_investment();

-- POPULATED VERIFICATION QUERIES
  SELECT p.Project_ID, p.Project_Name, c.Company_Name, ic.Category_Name
  FROM INDUSTRIAL_PROJECT p
  JOIN COMPANY c ON c.Company_ID=p.Company_ID
  JOIN INDUSTRY_CATEGORY ic ON ic.Category_ID=p.Category_ID
  ORDER BY p.Project_ID;

  SELECT h.Hearing_ID, h.Hearing_Date, s.Stakeholder_Name,
        hp.Attendance_Status, pc.Concern_ID, pc.Concern_Status
  FROM PUBLIC_HEARING h
  LEFT JOIN HEARING_PARTICIPATION hp ON hp.Hearing_ID=h.Hearing_ID
  LEFT JOIN STAKEHOLDER s ON s.Stakeholder_ID=hp.Stakeholder_ID
  LEFT JOIN PUBLIC_CONCERN pc ON pc.Hearing_ID=h.Hearing_ID
  ORDER BY h.Hearing_ID, s.Stakeholder_ID, pc.Concern_ID;

  SELECT p.Project_Name, cr.Compliance_Period, cr.Compliance_Status,
        cr.Corrective_Action
  FROM COMPLIANCE_REPORT cr
  JOIN INDUSTRIAL_PROJECT p ON p.Project_ID=cr.Project_ID
  ORDER BY p.Project_ID;

  SELECT p.Project_Name, ca.Application_Type, ca.Application_Status
  FROM CONSENT_APPLICATION ca
  JOIN INDUSTRIAL_PROJECT p ON p.Project_ID=ca.Project_ID
  WHERE ca.Application_Status IN ('Submitted','Under Review')
  ORDER BY ca.Application_ID;

  SELECT pr.Project_ID, p.Project_Name, r.Regulation_Name, pr.Applicability_Basis
  FROM PROJECT_REGULATION pr
  JOIN INDUSTRIAL_PROJECT p ON p.Project_ID=pr.Project_ID
  JOIN REGULATION r ON r.Regulation_ID=pr.Regulation_ID
  ORDER BY pr.Project_ID, pr.Regulation_ID;

-- ROW-COUNT EVIDENCE QUERY
  SELECT 'COMPANY' AS Table_Name, COUNT(*) AS Row_Count FROM COMPANY
  UNION ALL SELECT 'INDUSTRY_CATEGORY', COUNT(*) FROM INDUSTRY_CATEGORY
  UNION ALL SELECT 'INDUSTRIAL_PROJECT', COUNT(*) FROM INDUSTRIAL_PROJECT
  UNION ALL SELECT 'EIR_REPORT', COUNT(*) FROM EIR_REPORT
  UNION ALL SELECT 'REGULATION', COUNT(*) FROM REGULATION
  UNION ALL SELECT 'PROJECT_REGULATION', COUNT(*) FROM PROJECT_REGULATION
  UNION ALL SELECT 'PUBLIC_HEARING', COUNT(*) FROM PUBLIC_HEARING
  UNION ALL SELECT 'STAKEHOLDER', COUNT(*) FROM STAKEHOLDER
  UNION ALL SELECT 'HEARING_PARTICIPATION', COUNT(*) FROM HEARING_PARTICIPATION
  UNION ALL SELECT 'PUBLIC_CONCERN', COUNT(*) FROM PUBLIC_CONCERN
  UNION ALL SELECT 'RESPONSE_COMMITMENT', COUNT(*) FROM RESPONSE_COMMITMENT
  UNION ALL SELECT 'CONSENT_APPLICATION', COUNT(*) FROM CONSENT_APPLICATION
  UNION ALL SELECT 'ENVIRONMENTAL_INSPECTION', COUNT(*) FROM ENVIRONMENTAL_INSPECTION
    UNION ALL SELECT 'COMPLIANCE_REPORT', COUNT(*) FROM COMPLIANCE_REPORT;
