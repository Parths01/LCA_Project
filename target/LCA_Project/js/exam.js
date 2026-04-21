/**
 * LCA Exam Interface JavaScript
 * Handles: Timer, Navigation, Auto-Save (AJAX), Tab-Switch Detection, Auto-Submit
 */

/* ─── State ──────────────────────────────────────────── */
let currentQuestion  = 0;
let remainingSeconds = parseInt(document.getElementById('remainingSeconds').value) || 3600;
let attemptId        = parseInt(document.getElementById('attemptId').value);
let examId           = parseInt(document.getElementById('examId').value);
let totalQuestions   = parseInt(document.getElementById('totalQuestions').value);
let answered         = new Set();
let marked           = new Set();
let autoSaveTimer    = null;
let countdownInterval= null;
let submitted        = false;

const ctx = document.getElementById('contextPath').value;

/* ─── DOM refs ───────────────────────────────────────── */
const timerEl        = document.getElementById('timer');
const autosaveEl     = document.getElementById('autosaveStatus');
const questionsEl    = document.querySelectorAll('.question-card');
const qBtns          = document.querySelectorAll('.q-btn');

/* ─── Init ───────────────────────────────────────────── */
document.addEventListener('DOMContentLoaded', function () {
    showQuestion(currentQuestion);
    startTimer();
    startAutoSave();
    initTabSwitch();
    loadSavedAnswers();
});

/* ─── Timer ──────────────────────────────────────────── */
function startTimer() {
    countdownInterval = setInterval(() => {
        remainingSeconds--;
        updateTimerDisplay();

        if (remainingSeconds <= 0) {
            clearInterval(countdownInterval);
            autoSubmit();
        }
    }, 1000);
}

function updateTimerDisplay() {
    const h = Math.floor(remainingSeconds / 3600);
    const m = Math.floor((remainingSeconds % 3600) / 60);
    const s = remainingSeconds % 60;
    timerEl.textContent = (h > 0 ? pad(h) + ':' : '') + pad(m) + ':' + pad(s);

    timerEl.className = 'timer-box';
    if (remainingSeconds < 300) timerEl.classList.add('danger');
    else if (remainingSeconds < 600) timerEl.classList.add('warning');
}

function pad(n) { return n < 10 ? '0' + n : n; }

/* ─── Question Navigation ────────────────────────────── */
function showQuestion(idx) {
    questionsEl.forEach((q, i) => q.classList.toggle('hidden', i !== idx));
    qBtns.forEach((b, i) => {
        b.classList.remove('current');
        if (i === idx) b.classList.add('current');
    });
    currentQuestion = idx;
    document.getElementById('qCounter').textContent = (idx + 1) + ' / ' + totalQuestions;
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function prevQuestion() { if (currentQuestion > 0) showQuestion(currentQuestion - 1); }
function nextQuestion()  { if (currentQuestion < totalQuestions - 1) showQuestion(currentQuestion + 1); }

function markForReview() {
    const qId = getQuestionId(currentQuestion);
    if (marked.has(currentQuestion)) {
        marked.delete(currentQuestion);
        qBtns[currentQuestion].classList.remove('marked');
    } else {
        marked.add(currentQuestion);
        qBtns[currentQuestion].classList.add('marked');
    }
}

function getQuestionId(idx) {
    return questionsEl[idx].dataset.questionId;
}

/* ─── Mark answered ──────────────────────────────────── */
function onAnswerSelected(idx) {
    answered.add(idx);
    if (!marked.has(idx)) {
        qBtns[idx].classList.add('answered');
        qBtns[idx].classList.remove('unanswered');
    }
    triggerAutoSave(idx);
}

/* ─── Auto Save (AJAX) ───────────────────────────────── */
function startAutoSave() {
    autoSaveTimer = setInterval(() => saveCurrentQuestion(), 30000); // every 30s
}

function saveCurrentQuestion() {
    const idx       = currentQuestion;
    const qId       = getQuestionId(idx);
    const qCard     = questionsEl[idx];
    const type      = qCard.dataset.type;

    let selectedOption    = null;
    let descriptiveAnswer = null;

    if (type === 'MCQ') {
        const checked = qCard.querySelector('input[type="radio"]:checked');
        if (checked) selectedOption = checked.value;
    } else {
        const ta = qCard.querySelector('textarea');
        if (ta) descriptiveAnswer = ta.value;
    }

    doAutoSave(qId, selectedOption, descriptiveAnswer);
}

function triggerAutoSave(idx) {
    clearTimeout(window._saveDebounce);
    window._saveDebounce = setTimeout(() => {
        const qId   = getQuestionId(idx);
        const qCard = questionsEl[idx];
        const type  = qCard.dataset.type;
        let selOpt  = null, descAns = null;

        if (type === 'MCQ') {
            const chk = qCard.querySelector('input[type="radio"]:checked');
            if (chk) selOpt = chk.value;
        } else {
            const ta = qCard.querySelector('textarea');
            if (ta) descAns = ta.value;
        }
        doAutoSave(qId, selOpt, descAns);
    }, 500);
}

function doAutoSave(questionId, selectedOption, descriptiveAnswer) {
    setAutosaveStatus('saving');
    const body = new URLSearchParams({
        attemptId: attemptId,
        questionId: questionId,
        selectedOption: selectedOption || '',
        descriptiveAnswer: descriptiveAnswer || ''
    });

    fetch(ctx + '/exam/autosave', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: body.toString()
    })
    .then(r => r.json())
    .then(data => {
        if (data.status === 'ok') setAutosaveStatus('saved');
        else setAutosaveStatus('');
    })
    .catch(() => setAutosaveStatus(''));
}

function setAutosaveStatus(state) {
    autosaveEl.className = 'autosave-indicator';
    if (state === 'saving') {
        autosaveEl.textContent = '⟳ Saving...';
        autosaveEl.classList.add('saving');
    } else if (state === 'saved') {
        autosaveEl.textContent = '✓ Saved';
        autosaveEl.classList.add('saved');
        setTimeout(() => { autosaveEl.textContent = ''; }, 2000);
    } else {
        autosaveEl.textContent = '';
    }
}

function loadSavedAnswers() {
    // Mark pre-answered questions on load (server sets data-answered)
    questionsEl.forEach((q, i) => {
        if (q.dataset.answered === 'true') {
            answered.add(i);
            qBtns[i].classList.add('answered');
        }
    });
}

/* ─── Tab Switch Detection ───────────────────────────── */
function initTabSwitch() {
    document.addEventListener('visibilitychange', function () {
        if (document.hidden && !submitted) {
            fetch(ctx + '/exam/tabswitch', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'examId=' + examId
            });
            showTabSwitchWarning();
        }
    });

    // Prevent right click
    document.addEventListener('contextmenu', e => e.preventDefault());

    // Prevent copy-paste
    document.addEventListener('copy',  e => e.preventDefault());
    document.addEventListener('paste', e => e.preventDefault());
}

function showTabSwitchWarning() {
    const warn = document.getElementById('tabSwitchWarning');
    if (warn) {
        warn.style.display = 'flex';
        setTimeout(() => { warn.style.display = 'none'; }, 3000);
    }
}

/* ─── Submit ─────────────────────────────────────────── */
function autoSubmit() {
    if (submitted) return;
    submitted = true;
    clearInterval(countdownInterval);
    clearInterval(autoSaveTimer);
    document.getElementById('submitType').value = 'AUTO';
    document.getElementById('examForm').submit();
}

function manualSubmit() {
    if (submitted) return;
    if (!confirm('Are you sure you want to submit the exam? You cannot change answers after submission.')) return;
    submitted = true;
    clearInterval(countdownInterval);
    clearInterval(autoSaveTimer);
    document.getElementById('submitType').value = 'MANUAL';
    document.getElementById('examForm').submit();
}

/* ─── Prevent navigation during exam ────────────────── */
window.addEventListener('beforeunload', function(e) {
    if (!submitted) {
        e.preventDefault();
        e.returnValue = '';
    }
});
