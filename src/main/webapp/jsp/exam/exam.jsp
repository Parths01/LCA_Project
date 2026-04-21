<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
  com.lca.model.User sessionUser = (com.lca.model.User) session.getAttribute("user");
  if (sessionUser == null) { response.sendRedirect(request.getContextPath()+"/jsp/auth/login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Exam – LCA System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <!-- Hidden fields for JS -->
  <input type="hidden" id="remainingSeconds" value="${requestScope.remainingSeconds}">
  <input type="hidden" id="attemptId"        value="${requestScope.attempt.attemptId}">
  <input type="hidden" id="examId"           value="${requestScope.exam.examId}">
  <input type="hidden" id="totalQuestions"   value="${requestScope.questions.size()}">
  <input type="hidden" id="contextPath"      value="${pageContext.request.contextPath}">
</head>
<body style="overflow:hidden">

<!-- Tab Switch Warning Overlay -->
<div id="tabSwitchWarning" style="display:none;position:fixed;inset:0;background:rgba(0,0,0,.85);z-index:9999;align-items:center;justify-content:center;flex-direction:column">
  <div style="font-size:3rem">⚠️</div>
  <h2 style="color:#f87171;margin:.5rem 0">Tab Switch Detected!</h2>
  <p style="color:#94a3b8">This activity has been logged. Please stay on the exam page.</p>
</div>

<!-- Exam Header -->
<div class="exam-header">
  <div>
    <h2 style="font-size:1rem;margin:0">${requestScope.exam.examName}</h2>
    <p style="color:var(--text-muted);font-size:.8rem;margin:0">
      ${sessionUser.getName()} &bull; <span id="qCounter">1 / ${requestScope.questions.size()}</span>
    </p>
  </div>
  <div class="d-flex gap-2 align-center">
    <span id="autosaveStatus" class="autosave-indicator"></span>
    <div class="timer-box" id="timer">--:--</div>
  </div>
</div>

<!-- Submit form (hidden, submitted by JS) -->
<form id="examForm" action="${pageContext.request.contextPath}/exam/submit" method="post">
  <input type="hidden" name="submitType" id="submitType" value="MANUAL">
</form>

<div style="padding:1rem 2rem;max-width:1400px;margin:80px auto 0">
  <div class="exam-layout">

    <!-- Questions Area -->
    <div>
      <c:forEach items="${requestScope.questions}" var="q" varStatus="idx">
        <div class="question-card hidden"
             data-question-id="${q.questionId}"
             data-type="${q.type}"
             data-answered="${q.type=='SUBJECTIVE' ? 'false' : 'false'}">

          <div class="question-number">
            Question ${idx.count} of ${requestScope.questions.size()} •
            <span class="badge ${q.type=='MCQ' ? 'badge-mcq' : 'badge-subjective'}">${q.type}</span>
            • ${q.marks} Mark${q.marks>1?'s':''}
          </div>

          <div class="question-text">${q.questionText}</div>

          <!-- MCQ Options -->
          <c:if test="${q.type == 'MCQ'}">
            <div class="options-list">
              <c:forEach items="${q.options}" var="opt">
                <label class="option-item" id="opt-${opt.optionId}">
                  <input type="radio"
                         name="q_${q.questionId}"
                         value="${opt.optionId}"
                         onchange="onAnswerSelected(${idx.index}); document.getElementById('opt-${opt.optionId}').classList.add('selected')">
                  ${opt.optionText}
                </label>
              </c:forEach>
            </div>
          </c:if>

          <!-- Subjective -->
          <c:if test="${q.type == 'SUBJECTIVE'}">
            <textarea class="subjective-answer"
                      placeholder="Write your answer here..."
                      oninput="onAnswerSelected(${idx.index}); triggerAutoSave(${idx.index})"></textarea>
          </c:if>

          <!-- Navigation buttons inside question card -->
          <div class="exam-nav-btns" style="margin-top:1.5rem">
            <button type="button" onclick="prevQuestion()" class="btn btn-secondary">← Previous</button>
            <div class="d-flex gap-1">
              <button type="button" onclick="markForReview()" class="btn btn-warning">🔖 Mark for Review</button>
              <button type="button" onclick="saveCurrentQuestion()" class="btn btn-outline btn-sm">💾 Save</button>
            </div>
            <c:choose>
              <c:when test="${idx.last}">
                <button type="button" onclick="manualSubmit()" class="btn btn-success">
                  ✅ Submit Exam
                </button>
              </c:when>
              <c:otherwise>
                <button type="button" onclick="nextQuestion()" class="btn btn-primary">Next →</button>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </c:forEach>
    </div>

    <!-- Question Navigation Panel -->
    <div class="question-nav-panel">
      <h3>📋 Questions</h3>
      <div class="q-nav-grid">
        <c:forEach items="${requestScope.questions}" var="q" varStatus="idx">
          <button class="q-btn" onclick="showQuestion(${idx.index})">${idx.count}</button>
        </c:forEach>
      </div>
      <div class="nav-legend">
        <div class="legend-item"><div class="legend-dot current"></div> Current</div>
        <div class="legend-item"><div class="legend-dot answered"></div> Answered</div>
        <div class="legend-item"><div class="legend-dot marked"></div> Marked</div>
        <div class="legend-item"><div class="legend-dot unanswered"></div> Unanswered</div>
      </div>
      <hr style="border-color:var(--dark-border);margin:1rem 0">
      <button onclick="manualSubmit()" class="btn btn-success btn-block">
        ✅ Submit Exam
      </button>
    </div>
  </div>
</div>

<script src="${pageContext.request.contextPath}/js/exam.js"></script>
</body>
</html>
