# LCA Project — Setup & Run Guide

## Integrated Internship & Online Examination Management System
Dr. Geeta Mete Case Study | LCA2 & LCA3 (Total: 67 marks)

---

## Prerequisites
- Java 11+
- Maven 3.6+
- MySQL 8.0+ (running locally)
- Apache Tomcat 9.x

---

## Step 1: Database Setup
```bash
mysql -u root -p < database/lca_schema.sql
```
This creates the `lca_db` database with all 13 tables and sample data.

---

## Step 2: Configure DB Password (if not `root`)
Edit `src/main/java/com/lca/util/DBUtil.java`:
```java
private static final String JDBC_PASSWORD = "your_password_here";
```

---

## Step 3: Build the WAR File
```bash
cd "/home/parth/Documents/MIT workSpace/Java/LCA_Project"
mvn clean package -DskipTests
```
WAR will be in `target/LCA_Project.war`

---

## Step 4: Deploy to Tomcat
```bash
# Option A: Copy WAR to Tomcat webapps
cp target/LCA_Project.war /path/to/tomcat/webapps/

# Start Tomcat
/path/to/tomcat/bin/startup.sh
```

---

## Step 5: Access the Application
Open browser: **http://localhost:8080/LCA_Project/**

---

## Demo Login Credentials

| Role    | Email                   | Password   |
|---------|-------------------------|------------|
| Admin   | admin@lca.com           | admin123   |
| Student | parth@student.com       | admin123   |
| Student | priya@student.com       | admin123   |
| Student | rahul@student.com       | admin123   |

> **Note:** Password `admin123` is BCrypt-hashed in DB. The hash `$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8RDkfFQL9AZi8gHjj2` corresponds to `admin123`.

---

## User Flow

### Admin Flow
1. Login as admin → Admin Dashboard
2. Manage Companies (Add/Edit/Delete)
3. Post Internship listings
4. View Applications → Shortlist → Select students
5. View 5 Reports: Selected per company, App counts, Rank list, Q Analysis, Security logs

### Student Flow
1. Register (new student) OR Login
2. Dashboard → View applications & exam status
3. Browse Internships (CGPA-filtered, already-applied hidden)
4. Apply (transaction: applications + application_logs)
5. Wait to be SELECTED by Admin
6. Take Exam (timed, server-controlled)
   - AJAX auto-save every 30s
   - Tab-switch detection → logged to audit_logs
   - Auto-submit on timer expiry
7. View Result (Pass if ≥ 50%)

---

## Project Structure (Key Files)

```
src/main/java/com/lca/
├── dao/          ← JDBC layer (ApplicationDAO, ExamDAO with transactions)
├── model/        ← 10 POJO classes
├── servlet/      ← Controllers (15+ servlets)
├── filter/       ← AuthFilter, RoleFilter, SessionBindingFilter
└── util/         ← DBUtil, PasswordUtil

src/main/webapp/
├── WEB-INF/web.xml     ← All mappings
├── css/style.css       ← Dark theme UI
├── js/exam.js          ← Timer + AJAX + Anti-cheat
└── jsp/                ← 12+ JSP view pages

database/
└── lca_schema.sql      ← 13 tables + sample data
```

---

## Key Technical Features

| Feature | Implementation |
|---------|---------------|
| Session management | `HttpSession` + `is_logged_in` DB flag |
| Role-based access | `RoleFilter` (admin/* vs student/*) |
| Transaction 1 (Apply) | `conn.setAutoCommit(false)` + commit/rollback |
| Transaction 2 (Submit) | MCQ eval + score calc + status update atomically |
| Duplicate prevention | `UNIQUE(student_id, internship_id)` constraint |
| Anti-cheating | JS visibilitychange → AJAX → audit_logs |
| Session hijacking | IP binding in `SessionBindingFilter` |
| CGPA filtering | SQL WHERE with JOIN on companies.eligibility_cgpa |
| Auto-submit | JS setTimeout → hidden form POST |
| Resume exam | Check existing `IN_PROGRESS` attempt |
