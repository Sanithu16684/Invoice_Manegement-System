package com.ims.controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.ims.entity.Status;
import com.ims.util.HibernateUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.hibernate.Session;
import org.hibernate.query.Query;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class StatusServlet extends HttpServlet {
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        PrintWriter out = resp.getWriter();
        JsonObject jsonResponse = new JsonObject();

        Session session = null;
        try {
            session = HibernateUtil.getSessionFactory().openSession();
            Query<Status> query = session.createQuery("FROM Status ORDER BY value", Status.class);
            List<Status> statuses = query.getResultList();

            JsonArray statusArray = new JsonArray();
            for (Status status : statuses) {
                JsonObject statusObj = new JsonObject();
                statusObj.addProperty("id", status.getId());
                statusObj.addProperty("value", status.getValue());
                statusArray.add(statusObj);
            }

            jsonResponse.addProperty("success", true);
            jsonResponse.add("statuses", statusArray);

        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Error loading statuses: " + e.getMessage());
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        } finally {
            if (session != null) {
                session.close();
            }
            out.print(gson.toJson(jsonResponse));
            out.flush();
            out.close();
        }
    }
}