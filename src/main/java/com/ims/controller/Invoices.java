package com.ims.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.ims.entity.Invoice;
import com.ims.model.InvoiceModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class Invoices extends HttpServlet {
    private final Gson gson = new Gson();
    private final InvoiceModel invoiceModel = new InvoiceModel();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();

        String path = req.getServletPath();

        try {
            if ("/invoices".equals(path)) {
                List<Invoice> invoiceList = invoiceModel.getAllInvoices();

                com.google.gson.JsonArray jsonArray = new com.google.gson.JsonArray();

                for (Invoice inv : invoiceList) {
                    JsonObject obj = new JsonObject();
                    obj.addProperty("id", inv.getId());
                    obj.addProperty("invoice_number", inv.getInvoiceNumber());
                    obj.addProperty("customer_name", inv.getCustomerName());
                    obj.addProperty("invoice_date", inv.getInvoiceDate() != null ? inv.getInvoiceDate().toString() : "");
                    obj.addProperty("due_date", inv.getDueDate() != null ? inv.getDueDate().toString() : "");
                    obj.addProperty("total", inv.getTotal());

                    String statusValue = "pending";
                    if (inv.getStatus() != null && inv.getStatus().getValue() != null) {
                        statusValue = inv.getStatus().getValue().toLowerCase();
                    }
                    obj.addProperty("status", statusValue);

                    jsonArray.add(obj);
                }

                out.print(gson.toJson(jsonArray));
                resp.setStatus(HttpServletResponse.SC_OK);

            } else if ("/get-invoice".equals(path)) {
                String idParam = req.getParameter("id");
                if (idParam != null && !idParam.isEmpty()) {
                    int id = Integer.parseInt(idParam);
                    Invoice invoice = invoiceModel.getInvoiceById(id);

                    if (invoice != null) {
                        JsonObject obj = new JsonObject();
                        obj.addProperty("id", invoice.getId());
                        obj.addProperty("invoice_number", invoice.getInvoiceNumber());
                        obj.addProperty("customer_name", invoice.getCustomerName());
                        obj.addProperty("customer_email", invoice.getCustomerEmail());
                        obj.addProperty("customer_phone", invoice.getCustomerPhone());

                        obj.addProperty("invoice_date", invoice.getInvoiceDate() != null ? invoice.getInvoiceDate().toString() : "");
                        obj.addProperty("due_date", invoice.getDueDate() != null ? invoice.getDueDate().toString() : "");

                        obj.addProperty("subtotal", invoice.getSubtotal());
                        obj.addProperty("tax", invoice.getTax());
                        obj.addProperty("total", invoice.getTotal());
                        obj.addProperty("notes", invoice.getNotes());
                        obj.addProperty("items", invoice.getItems());


                        String statusValue = "pending";
                        if (invoice.getStatus() != null && invoice.getStatus().getValue() != null) {
                            statusValue = invoice.getStatus().getValue().toLowerCase();
                        }
                        obj.addProperty("status", statusValue);

                        out.print(gson.toJson(obj));
                        resp.setStatus(HttpServletResponse.SC_OK);
                    } else {
                        JsonObject error = new JsonObject();
                        error.addProperty("status", "error");
                        error.addProperty("message", "Invoice not found");
                        out.print(gson.toJson(error));
                        resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    }
                } else {
                    JsonObject error = new JsonObject();
                    error.addProperty("status", "error");
                    error.addProperty("message", "Invoice ID is missing");
                    out.print(gson.toJson(error));
                    resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                }
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            e.printStackTrace();
            JsonObject error = new JsonObject();
            error.addProperty("status", "error");
            error.addProperty("message", e.getMessage());
            out.print(gson.toJson(error));
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        } finally {
            out.flush();
            out.close();
        }
    }


    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();
        JsonObject jsonResponse = new JsonObject();

        String path = req.getServletPath();

        try {

            StringBuilder requestBody = new StringBuilder();
            BufferedReader reader = req.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                requestBody.append(line);
            }
            JsonObject requestData = gson.fromJson(requestBody.toString(), JsonObject.class);


            if ("/create-invoice".equals(path)) {
                String invoiceNumber = requestData.has("invoice_number") ? requestData.get("invoice_number").getAsString() : null;
                String status = requestData.has("status") ? requestData.get("status").getAsString() : "PENDING";
                String invoiceDate = requestData.has("invoice_date") ? requestData.get("invoice_date").getAsString() : null;
                String dueDate = requestData.has("due_date") ? requestData.get("due_date").getAsString() : null;
                String customerName = requestData.has("customer_name") ? requestData.get("customer_name").getAsString() : null;
                String customerEmail = requestData.has("customer_email") ? requestData.get("customer_email").getAsString() : null;
                String customerPhone = requestData.has("customer_phone") ? requestData.get("customer_phone").getAsString() : null;

                String itemsJson = requestData.has("items") ? gson.toJson(requestData.get("items").getAsJsonArray()) : null;
                double subtotal = requestData.has("subtotal") ? requestData.get("subtotal").getAsDouble() : 0.0;
                double tax = requestData.has("tax") ? requestData.get("tax").getAsDouble() : 0.0;
                double total = requestData.has("total") ? requestData.get("total").getAsDouble() : 0.0;
                String notes = requestData.has("notes") ? requestData.get("notes").getAsString() : null;

                Invoice savedInvoice = invoiceModel.saveInvoice(
                        invoiceNumber, null, status, invoiceDate, dueDate,
                        customerName, customerEmail, customerPhone,
                        itemsJson, subtotal, tax, total, notes
                );

                jsonResponse.addProperty("status", "success");
                jsonResponse.addProperty("message", "Invoice created successfully");
                jsonResponse.addProperty("id", savedInvoice.getId());
                resp.setStatus(HttpServletResponse.SC_OK);

            }

            else if ("/delete-invoice".equals(path)) {
                int id = requestData.has("id") ? requestData.get("id").getAsInt() : 0;
                if (id > 0) {
                    boolean isDeleted = invoiceModel.deleteInvoice(id);
                    if (isDeleted) {
                        jsonResponse.addProperty("status", "success");
                        jsonResponse.addProperty("message", "Invoice deleted");
                    } else {
                        jsonResponse.addProperty("status", "error");
                        jsonResponse.addProperty("message", "Invoice not found");
                    }
                } else {
                    jsonResponse.addProperty("status", "error");
                    jsonResponse.addProperty("message", "Invalid ID");
                }
                resp.setStatus(HttpServletResponse.SC_OK);
            }

            else if ("/update-invoice".equals(path)) {
                int id = requestData.has("id") ? requestData.get("id").getAsInt() : 0;
                String status = requestData.has("status") ? requestData.get("status").getAsString() : "PENDING";
                String invoiceDate = requestData.has("invoice_date") ? requestData.get("invoice_date").getAsString() : null;
                String dueDate = requestData.has("due_date") ? requestData.get("due_date").getAsString() : null;
                String customerName = requestData.has("customer_name") ? requestData.get("customer_name").getAsString() : null;
                String customerEmail = requestData.has("customer_email") ? requestData.get("customer_email").getAsString() : null;
                String customerPhone = requestData.has("customer_phone") ? requestData.get("customer_phone").getAsString() : null;

                String itemsJson = requestData.has("items") ? gson.toJson(requestData.get("items").getAsJsonArray()) : null;
                double subtotal = requestData.has("subtotal") ? requestData.get("subtotal").getAsDouble() : 0.0;
                double tax = requestData.has("tax") ? requestData.get("tax").getAsDouble() : 0.0;
                double total = requestData.has("total") ? requestData.get("total").getAsDouble() : 0.0;
                String notes = requestData.has("notes") ? requestData.get("notes").getAsString() : null;

                invoiceModel.updateInvoice(id, status, invoiceDate, dueDate, customerName, customerEmail, customerPhone, itemsJson, subtotal, tax, total, notes);

                jsonResponse.addProperty("status", "success");
                jsonResponse.addProperty("message", "Invoice updated successfully");
                resp.setStatus(HttpServletResponse.SC_OK);
            }

            out.print(gson.toJson(jsonResponse));

        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.addProperty("status", "error");
            jsonResponse.addProperty("message", e.getMessage());
            out.print(gson.toJson(jsonResponse));
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        } finally {
            out.flush();
            out.close();
        }
    }
}