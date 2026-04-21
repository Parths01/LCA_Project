package com.lca.model;

import java.sql.Date;
import java.sql.Timestamp;

public class Internship {
    private int internshipId;
    private int companyId;
    private String role;
    private double stipend;
    private Date deadline;
    private Timestamp createdAt;
    // joined
    private String companyName;
    private String location;
    private double eligibilityCgpa;

    public Internship() {}

    public int getInternshipId()                    { return internshipId; }
    public void setInternshipId(int internshipId)   { this.internshipId = internshipId; }

    public int getCompanyId()               { return companyId; }
    public void setCompanyId(int companyId) { this.companyId = companyId; }

    public String getRole()             { return role; }
    public void setRole(String role)    { this.role = role; }

    public double getStipend()              { return stipend; }
    public void setStipend(double stipend)  { this.stipend = stipend; }

    public Date getDeadline()               { return deadline; }
    public void setDeadline(Date deadline)  { this.deadline = deadline; }

    public Timestamp getCreatedAt()                 { return createdAt; }
    public void setCreatedAt(Timestamp createdAt)   { this.createdAt = createdAt; }

    public String getCompanyName()                      { return companyName; }
    public void setCompanyName(String companyName)      { this.companyName = companyName; }

    public String getLocation()                 { return location; }
    public void setLocation(String location)    { this.location = location; }

    public double getEligibilityCgpa()                          { return eligibilityCgpa; }
    public void setEligibilityCgpa(double eligibilityCgpa)      { this.eligibilityCgpa = eligibilityCgpa; }
}
