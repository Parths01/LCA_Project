package com.lca.servlet.exam;

import com.lca.dao.ExamDAO;
import com.google.gson.JsonObject;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * ExamAutoSaveServlet - AJAX endpoint for saving individual answers during exam.
 * Called every 30s or on answer change.
 * Returns JSON { "status": "ok" } or { "status": "error", "message": "..." }
 */
public class ExamAutoSaveServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            int     attemptId   = Integer.parseInt(req.getParameter("attemptId"));
            int     questionId  = Integer.parseInt(req.getParameter("questionId"));
            String  selOptStr   = req.getParameter("selectedOption");
            String  descriptive = req.getParameter("descriptiveAnswer");

            Integer selectedOption = (selOptStr != null && !selOptStr.isEmpty())
                    ? Integer.parseInt(selOptStr) : null;

            examDAO.autoSaveAnswer(attemptId, questionId, selectedOption, descriptive);

            out.print("{\"status\":\"ok\"}");

        } catch (Exception e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"status\":\"error\",\"message\":\"" + e.getMessage() + "\"}");
        }
    }
}
