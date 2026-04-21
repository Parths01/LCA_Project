package com.lca.model;

import java.sql.Timestamp;

public class Application {
    private int applicationId;
    private int studentId;
    private int internshipId;
    private String status;  // APPLIED, SHORTLISTED, REJECTED, SELECTED
    private Timestamp appliedDate;
    // joined fields
    private String studentName;
    private String studentEmail;
    private double studentCgpa;
    private String internshipRole;
    private String companyName;

    public Application() {}

    public int getApplicationId()                       { return applicationId; }
    public void setApplicationId(int applicationId)     { this.applicationId = applicationId; }

    public int getStudentId()               { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public int getInternshipId()                    { return internshipId; }
    public void setInternshipId(int internshipId)   { this.internshipId = internshipId; }

    public String getStatus()               { return status; }
    public void setStatus(String status)    { this.status = status; }

    public Timestamp getAppliedDate()                   { return appliedDate; }
    public void setAppliedDate(Timestamp appliedDate)   { this.appliedDate = appliedDate; }

    public String getStudentName()                      { return studentName; }
    public void setStudentName(String studentName)      { this.studentName = studentName; }

    public String getStudentEmail()                     { return studentEmail; }
    public void setStudentEmail(String studentEmail)    { this.studentEmail = studentEmail; }

    public double getStudentCgpa()                      { return studentCgpa; }
    public void setStudentCgpa(double studentCgpa)      { this.studentCgpa = studentCgpa; }

    public String getInternshipRole()                       { return internshipRole; }
    public void setInternshipRole(String internshipRole)    { this.internshipRole = internshipRole; }

    public String getCompanyName()                      { return companyName; }
    public void setCompanyName(String companyName)      { this.companyName = companyName; }
}
