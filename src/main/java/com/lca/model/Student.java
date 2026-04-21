package com.lca.model;

public class Student {
    private int studentId;
    private int userId;
    private String course;
    private double cgpa;
    private String phone;
    // joined from users table
    private String name;
    private String email;

    public Student() {}

    public int getStudentId()               { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public int getUserId()              { return userId; }
    public void setUserId(int userId)   { this.userId = userId; }

    public String getCourse()               { return course; }
    public void setCourse(String course)    { this.course = course; }

    public double getCgpa()             { return cgpa; }
    public void setCgpa(double cgpa)    { this.cgpa = cgpa; }

    public String getPhone()            { return phone; }
    public void setPhone(String phone)  { this.phone = phone; }

    public String getName()             { return name; }
    public void setName(String name)    { this.name = name; }

    public String getEmail()            { return email; }
    public void setEmail(String email)  { this.email = email; }
}
