package com.lca.model;

import java.util.List;

public class Question {
    private int questionId;
    private int examId;
    private String questionText;
    private String type;   // MCQ or SUBJECTIVE
    private int marks;
    private List<Option> options;

    public Question() {}

    public int getQuestionId()                  { return questionId; }
    public void setQuestionId(int questionId)   { this.questionId = questionId; }

    public int getExamId()              { return examId; }
    public void setExamId(int examId)   { this.examId = examId; }

    public String getQuestionText()                 { return questionText; }
    public void setQuestionText(String questionText){ this.questionText = questionText; }

    public String getType()             { return type; }
    public void setType(String type)    { this.type = type; }

    public int getMarks()           { return marks; }
    public void setMarks(int marks) { this.marks = marks; }

    public List<Option> getOptions()                { return options; }
    public void setOptions(List<Option> options)    { this.options = options; }
}
