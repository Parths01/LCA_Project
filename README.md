# LCA Project: Integrated Internship and Online Examination Management System

Case Study: Dr. Geeta Mete | Submission: LCA 2 and LCA 3 | Total Marks: 67

## 1. Case Study Overview

This project is built as a complete academic case-study implementation for LCA 2 and LCA 3. It solves a common campus placement problem by combining internship application workflows and online examination workflows into one secure web system.

### 1.1 Problem Statement

Many institutes handle internship applications and screening exams in separate manual systems. This causes data inconsistency, delayed decisions, and weak security tracking. The objective of this project is to create one integrated platform where:

- Admin can manage companies, internships, applications, and reports
- Students can register, apply, and take time-bound exams
- Security and audit trails are captured for suspicious behavior

### 1.2 Objectives

- Centralize internship and exam management in one portal
- Enforce role-based authorization for admin and student users
- Prevent duplicate applications and improper access
- Support transaction-safe operations for key workflows
- Provide admin analytics and reports for decision making

### 1.3 Main Actors

- Admin
- Student

### 1.4 Functional Scope

- Authentication and session handling
- Company and internship management
- Student registration and profile management
- Internship application flow
- Online objective exam with auto-save and auto-submit
- Result generation and report dashboards
- Security logging and audit reporting

## 2. Technology Stack

| Layer | Technology | Version Used | Purpose |
|------|------------|--------------|---------|
| Language | Java | 11+ | Core backend development |
| Build Tool | Maven | 3.6+ | Build, dependency management, WAR packaging |
| Web Framework | Java Servlet + JSP | Servlet API 4 compatible | MVC-style web application |
| Database | MySQL Server | 8.0+ | Relational data storage |
| JDBC Driver | MySQL Connector/J | 8.x | Java to MySQL connectivity |
| Application Server | Apache Tomcat | 9.x | WAR deployment and runtime |
| Frontend | HTML, CSS, JavaScript | Browser native | UI, client validation, exam timer, AJAX auto-save |
| Security | BCrypt + Servlet Filters | N/A | Password hashing, authorization, session/IP checks |

## 3. Install Required Stack on Every Operating System

Use the commands below to install Java, Maven, MySQL, and Tomcat.

## 3.1 Windows 10 and 11

### Option A: Winget

~~~powershell
winget install EclipseAdoptium.Temurin.17.JDK
winget install Apache.Maven
winget install Oracle.MySQL
winget install Apache.Tomcat
~~~

### Option B: Chocolatey

~~~powershell
choco install temurin17 -y
choco install maven -y
choco install mysql -y
choco install tomcat -y
~~~

### Verify

~~~powershell
java -version
mvn -version
mysql --version
~~~

## 3.2 Ubuntu and Debian Linux

~~~bash
sudo apt update
sudo apt install -y openjdk-17-jdk maven mysql-server tomcat9
~~~

### Verify

~~~bash
java -version
mvn -version
mysql --version
systemctl status tomcat9
~~~

## 3.3 Fedora, RHEL, CentOS (DNF based)

~~~bash
sudo dnf install -y java-17-openjdk-devel maven mysql-server tomcat
~~~

### Verify

~~~bash
java -version
mvn -version
mysql --version
systemctl status tomcat
~~~

## 3.4 macOS

Install Homebrew if not installed:

~~~bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
~~~

Install stack:

~~~bash
brew install openjdk@17 maven mysql tomcat
~~~

Start services:

~~~bash
brew services start mysql
brew services start tomcat
~~~

### Verify

~~~bash
java -version
mvn -version
mysql --version
~~~

## 4. Complete Setup and Run Guide

## 4.1 Project Preparation

~~~bash
cd "/home/parth/Documents/MIT workSpace/Java/LCA_Project"
~~~

## 4.2 Create Database and Seed Data

~~~bash
mysql -u root -p < database/lca_schema.sql
~~~

This creates lca_db and loads all required tables and sample records.

## 4.3 Configure Database Credentials

Edit this file:

src/main/java/com/lca/util/DBUtil.java

Update values according to your local MySQL configuration:

~~~java
private static final String JDBC_URL = "jdbc:mysql://localhost:3306/lca_db";
private static final String JDBC_USER = "root";
private static final String JDBC_PASSWORD = "your_password_here";
~~~

## 4.4 Build the Project

~~~bash
mvn clean package -DskipTests
~~~

Expected artifact:

target/LCA_Project.war

## 4.5 Deploy WAR to Tomcat

### Linux and macOS

~~~bash
cp target/LCA_Project.war /path/to/tomcat/webapps/
/path/to/tomcat/bin/startup.sh
~~~

### Windows

~~~powershell
copy target\LCA_Project.war C:\path\to\tomcat\webapps\
C:\path\to\tomcat\bin\startup.bat
~~~

## 4.6 Access Application

Open in browser:

http://localhost:8080/LCA_Project/

## 5. Demo Login Credentials

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@lca.com | admin123 |
| Student | parth@student.com | admin123 |
| Student | priya@student.com | admin123 |
| Student | rahul@student.com | admin123 |

Note:

- Password admin123 is stored as BCrypt hash in database
- Existing hash corresponds to admin123

## 6. User Journey

## 6.1 Admin Workflow

1. Login to admin dashboard
2. Manage companies and internship postings
3. Review applications and shortlist/select candidates
4. View reports: selected students, application counts, rank list, question analysis, security logs

## 6.2 Student Workflow

1. Register or login
2. Visit dashboard to track application and exam status
3. Browse eligible internships (CGPA-aware filtering)
4. Apply for internship
5. If selected, take timed online exam
6. Auto-save and anti-cheat logging run in background
7. Submit and view result (pass criteria: 50 percent or above)

## 7. Key Technical Features

| Feature | Implementation Summary |
|---------|------------------------|
| Session Management | HttpSession with login-state checks |
| Role Authorization | Filter-based route access control |
| Secure Passwords | BCrypt hashing |
| Application Transaction | Atomic apply operation with commit and rollback |
| Exam Submission Transaction | Atomic answer evaluation and score update |
| Duplicate Prevention | Unique constraint on student and internship pair |
| Anti-Cheating | Tab switch detection with audit logging |
| Session Protection | Session/IP binding validation |
| Resume Exam | Existing in-progress attempt detection |

## 8. Project Structure

~~~text
src/main/java/com/lca/
   dao/
   filter/
   model/
   servlet/
   util/

src/main/webapp/
   WEB-INF/web.xml
   css/style.css
   js/exam.js
   jsp/

database/
   lca_schema.sql
~~~

## 9. Troubleshooting

### Issue: Cannot connect to database

- Confirm MySQL service is running
- Confirm username, password, and JDBC URL in DBUtil.java
- Confirm lca_db exists

### Issue: 404 for application URL

- Confirm WAR is deployed inside Tomcat webapps folder
- Confirm Tomcat server is started
- Confirm context path is LCA_Project

### Issue: Build failed on Maven

- Run java -version and mvn -version to verify compatibility
- Run mvn clean package again after fixing dependency or environment issues

## 10. Thank You Note

Thank you for reviewing this project.

This work is submitted as part of my LCA 2 and LCA 3 case-study implementation. It reflects my effort to design and deliver a complete, practical, and secure internship plus online examination management system using Java web technologies.

I appreciate your time, feedback, and evaluation.
