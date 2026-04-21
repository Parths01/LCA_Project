package com.lca.model;

import java.sql.Timestamp;

public class ExamAttempt {
    private int attemptId;
    private int userId;
    private int examId;
    private Timestamp startTime;
    private Timestamp endTime;
    private String status;   // IN_PROGRESS, SUBMITTED, AUTO_SUBMITTED
    private double score;
    // joined
    private String examName;
    private int duration;
    private int totalMarks;
    private String studentName;

    public ExamAttempt() {}

    public int getAttemptId()               { return attemptId; }
    public void setAttemptId(int attemptId) { this.attemptId = attemptId; }

    public int getUserId()              { return userId; }
    public void setUserId(int userId)   { this.userId = userId; }

    public int getExamId()              { return examId; }
    public void setExamId(int examId)   { this.examId = examId; }

    public Timestamp getStartTime()                 { return startTime; }
    public void setStartTime(Timestamp startTime)   { this.startTime = startTime; }

    public Timestamp getEndTime()               { return endTime; }
    public void setEndTime(Timestamp endTime)   { this.endTime = endTime; }

    public String getStatus()               { return status; }
    public void setStatus(String status)    { this.status = status; }

    public double getScore()            { return score; }
    public void setScore(double score)  { this.score = score; }

    public String getExamName()                 { return examName; }
    public void setExamName(String examName)    { this.examName = examName; }

    public int getDuration()                { return duration; }
    public void setDuration(int duration)   { this.duration = duration; }

    public int getTotalMarks()                  { return totalMarks; }
    public void setTotalMarks(int totalMarks)   { this.totalMarks = totalMarks; }

    public String getStudentName()                  { return studentName; }
    public void setStudentName(String studentName)  { this.studentName = studentName; }
}
