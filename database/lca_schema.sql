-- =========================================================
-- Integrated Internship & Online Examination Management System
-- Database Schema - Dr. Geeta Mete Case Study
-- =========================================================

CREATE DATABASE IF NOT EXISTS lca_db;
USE lca_db;

-- =========================================================
-- 1. USERS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS users (
    user_id     INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    password    VARCHAR(255) NOT NULL,
    role        ENUM('ADMIN','STUDENT') NOT NULL,
    is_logged_in BOOLEAN DEFAULT FALSE,
    last_login  TIMESTAMP NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 2. STUDENTS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS students (
    student_id  INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT UNIQUE NOT NULL,
    course      VARCHAR(100) NOT NULL,
    cgpa        DECIMAL(3,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10),
    phone       VARCHAR(15) UNIQUE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =========================================================
-- 3. COMPANIES TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS companies (
    company_id      INT PRIMARY KEY AUTO_INCREMENT,
    company_name    VARCHAR(150) NOT NULL,
    location        VARCHAR(100) NOT NULL,
    eligibility_cgpa DECIMAL(3,2) NOT NULL CHECK (eligibility_cgpa BETWEEN 0 AND 10),
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- 4. INTERNSHIPS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS internships (
    internship_id   INT PRIMARY KEY AUTO_INCREMENT,
    company_id      INT NOT NULL,
    role            VARCHAR(100) NOT NULL,
    stipend         DECIMAL(10,2) CHECK (stipend >= 0),
    deadline        DATE NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE
);

-- =========================================================
-- 5. APPLICATIONS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS applications (
    application_id  INT PRIMARY KEY AUTO_INCREMENT,
    student_id      INT NOT NULL,
    internship_id   INT NOT NULL,
    status          ENUM('APPLIED','SHORTLISTED','REJECTED','SELECTED') DEFAULT 'APPLIED',
    applied_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(student_id, internship_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (internship_id) REFERENCES internships(internship_id) ON DELETE CASCADE
);

-- =========================================================
-- 6. APPLICATION LOGS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS application_logs (
    log_id          INT PRIMARY KEY AUTO_INCREMENT,
    application_id  INT,
    action          VARCHAR(100) NOT NULL,
    log_time        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(application_id) ON DELETE CASCADE
);

-- =========================================================
-- 7. EXAMS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS exams (
    exam_id     INT PRIMARY KEY AUTO_INCREMENT,
    exam_name   VARCHAR(150) NOT NULL,
    duration    INT NOT NULL CHECK (duration > 0),
    start_time  DATETIME NOT NULL,
    end_time    DATETIME NOT NULL,
    total_marks INT CHECK (total_marks > 0)
);

-- =========================================================
-- 8. QUESTIONS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS questions (
    question_id     INT PRIMARY KEY AUTO_INCREMENT,
    exam_id         INT NOT NULL,
    question_text   TEXT NOT NULL,
    type            ENUM('MCQ','SUBJECTIVE') NOT NULL,
    marks           INT NOT NULL CHECK (marks > 0),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE
);

-- =========================================================
-- 9. OPTIONS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS options (
    option_id       INT PRIMARY KEY AUTO_INCREMENT,
    question_id     INT NOT NULL,
    option_text     VARCHAR(255) NOT NULL,
    is_correct      BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE
);

-- =========================================================
-- 10. EXAM ATTEMPTS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS exam_attempts (
    attempt_id  INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT NOT NULL,
    exam_id     INT NOT NULL,
    start_time  DATETIME DEFAULT CURRENT_TIMESTAMP,
    end_time    DATETIME NULL,
    status      ENUM('IN_PROGRESS','SUBMITTED','AUTO_SUBMITTED') DEFAULT 'IN_PROGRESS',
    score       DECIMAL(6,2) DEFAULT 0,
    UNIQUE(user_id, exam_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id) ON DELETE CASCADE
);

-- =========================================================
-- 11. ANSWERS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS answers (
    answer_id           INT PRIMARY KEY AUTO_INCREMENT,
    attempt_id          INT NOT NULL,
    question_id         INT NOT NULL,
    selected_option     INT NULL,
    descriptive_answer  TEXT NULL,
    marks_awarded       DECIMAL(5,2) DEFAULT 0,
    UNIQUE(attempt_id, question_id),
    FOREIGN KEY (attempt_id) REFERENCES exam_attempts(attempt_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(question_id) ON DELETE CASCADE,
    FOREIGN KEY (selected_option) REFERENCES options(option_id) ON DELETE SET NULL
);

-- =========================================================
-- 12. AUDIT LOGS TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS audit_logs (
    log_id      INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT NULL,
    action      VARCHAR(255) NOT NULL,
    ip_address  VARCHAR(50),
    user_agent  VARCHAR(255),
    log_time    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- =========================================================
-- 13. SESSION TRACKING TABLE
-- =========================================================
CREATE TABLE IF NOT EXISTS session_tracking (
    session_id      VARCHAR(100) PRIMARY KEY,
    user_id         INT UNIQUE,
    ip_address      VARCHAR(50),
    user_agent      VARCHAR(255),
    login_time      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity   TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =========================================================
-- SAMPLE DATA
-- =========================================================

-- Admin user  (password = 'admin123' bcrypt hashed)
INSERT INTO users (name, email, password, role) VALUES
('Admin User', 'admin@lca.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8RDkfFQL9AZi8gHjj2', 'ADMIN');

-- Student users (password = 'student123' bcrypt hashed)
INSERT INTO users (name, email, password, role) VALUES
('Parth Suryawanshi', 'parth@student.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8RDkfFQL9AZi8gHjj2', 'STUDENT'),
('Priya Sharma', 'priya@student.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8RDkfFQL9AZi8gHjj2', 'STUDENT'),
('Rahul Desai', 'rahul@student.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8RDkfFQL9AZi8gHjj2', 'STUDENT');

-- Student profiles
INSERT INTO students (user_id, course, cgpa, phone) VALUES
(2, 'MCA', 8.50, '9876543210'),
(3, 'MCA', 7.20, '9876543211'),
(4, 'MCA', 6.10, '9876543212');

-- Companies
INSERT INTO companies (company_name, location, eligibility_cgpa) VALUES
('TCS (Tata Consultancy Services)', 'Mumbai', 7.00),
('Infosys', 'Pune', 6.50),
('Wipro Technologies', 'Bangalore', 7.50),
('Cognizant', 'Chennai', 6.00),
('HCL Technologies', 'Noida', 7.00);

-- Internships
INSERT INTO internships (company_id, role, stipend, deadline) VALUES
(1, 'Java Developer Intern', 15000.00, '2026-05-30'),
(1, 'Data Analyst Intern',   12000.00, '2026-05-30'),
(2, 'Full Stack Developer Intern', 18000.00, '2026-05-25'),
(3, 'Backend Developer Intern',    20000.00, '2026-05-20'),
(4, 'QA Automation Intern',        10000.00, '2026-06-01'),
(5, 'Cloud DevOps Intern',         16000.00, '2026-05-28');

-- Exam
INSERT INTO exams (exam_name, duration, start_time, end_time, total_marks) VALUES
('Java & Web Technologies Certification Exam', 60,
 '2026-04-25 10:00:00', '2026-04-25 23:59:00', 30);

-- MCQ Questions for exam_id=1
INSERT INTO questions (exam_id, question_text, type, marks) VALUES
(1, 'Which of the following is used to manage user sessions in Java Servlets?', 'MCQ', 2),
(1, 'What does JDBC stand for?', 'MCQ', 2),
(1, 'Which HTTP method is used to submit form data in the request body?', 'MCQ', 2),
(1, 'Which JSP tag is used to include another JSP file at request time?', 'MCQ', 2),
(1, 'What is the correct SQL to prevent duplicate rows in a table?', 'MCQ', 2),
(1, 'Which design pattern is used in MVC architecture for web apps?', 'MCQ', 2),
(1, 'What does the doGet() method handle in a Servlet?', 'MCQ', 2),
(1, 'Which annotation maps a Servlet to a URL pattern (Servlet 3.0+)?', 'MCQ', 2),
(1, 'What is the default scope of a JSP variable declared with <%! %>?', 'MCQ', 2),
(1, 'Which SQL clause is used to filter results from a grouped query?', 'MCQ', 2),
(1, 'Explain the lifecycle of a Servlet and how it handles concurrent requests.', 'SUBJECTIVE', 10);

-- Options for Q1 (HttpSession)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(1, 'HttpCookie', FALSE),
(1, 'HttpSession', TRUE),
(1, 'RequestDispatcher', FALSE),
(1, 'ServletContext', FALSE);

-- Options for Q2 (JDBC)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(2, 'Java Database Connector', FALSE),
(2, 'Java Data Base Connectivity', FALSE),
(2, 'Java DataBase Connectivity', TRUE),
(2, 'Joint Database Connection', FALSE);

-- Options for Q3 (POST)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(3, 'GET', FALSE),
(3, 'POST', TRUE),
(3, 'PUT', FALSE),
(3, 'HEAD', FALSE);

-- Options for Q4 (jsp:include)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(4, '<%@ include file="..." %>', FALSE),
(4, '<jsp:forward page="..." />', FALSE),
(4, '<jsp:include page="..." />', TRUE),
(4, '<c:import url="..." />', FALSE);

-- Options for Q5 (UNIQUE constraint)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(5, 'PRIMARY KEY', FALSE),
(5, 'UNIQUE constraint', TRUE),
(5, 'NOT NULL', FALSE),
(5, 'INDEX', FALSE);

-- Options for Q6 (MVC)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(6, 'Singleton', FALSE),
(6, 'Factory', FALSE),
(6, 'Front Controller', TRUE),
(6, 'Observer', FALSE);

-- Options for Q7 (doGet)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(7, 'HTTP POST requests', FALSE),
(7, 'HTTP GET requests', TRUE),
(7, 'Both GET and POST', FALSE),
(7, 'HTTP DELETE requests', FALSE);

-- Options for Q8 (@WebServlet)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(8, '@Servlet', FALSE),
(8, '@WebServlet', TRUE),
(8, '@HttpServlet', FALSE),
(8, '@URLPattern', FALSE);

-- Options for Q9 (page scope)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(9, 'page', FALSE),
(9, 'session', FALSE),
(9, 'application (class-level)', TRUE),
(9, 'request', FALSE);

-- Options for Q10 (HAVING)
INSERT INTO options (question_id, option_text, is_correct) VALUES
(10, 'WHERE', FALSE),
(10, 'HAVING', TRUE),
(10, 'FILTER', FALSE),
(10, 'ON', FALSE);
