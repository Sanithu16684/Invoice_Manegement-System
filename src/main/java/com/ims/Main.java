package com.ims;

import org.apache.catalina.Context;
import org.apache.catalina.LifecycleException;
import org.apache.catalina.startup.Tomcat;

import java.io.File;

public class Main {
    private static final int SERVER_PORT = 8080;
    private static final String CONTEXT_PATH = "/ims";
    private static final String WEBAPP_DIR = "src/main/webapp";

    public static void main(String[] args) {
        System.out.println("🚀 Starting Invoice Management System...");

        try {
            Tomcat tomcat = new Tomcat();
            tomcat.setPort(SERVER_PORT);
            tomcat.getConnector();

            String webappPath = new File(WEBAPP_DIR).getAbsolutePath();
            Context context = tomcat.addWebapp(CONTEXT_PATH, webappPath);

            Tomcat.addServlet(context, "InvoicesServlet", new com.ims.controller.Invoices());

            context.addServletMappingDecoded("/invoices", "InvoicesServlet");
            context.addServletMappingDecoded("/create-invoice", "InvoicesServlet");
            context.addServletMappingDecoded("/get-invoice", "InvoicesServlet");
            context.addServletMappingDecoded("/update-invoice", "InvoicesServlet");
            context.addServletMappingDecoded("/delete-invoice", "InvoicesServlet");

            Tomcat.addServlet(context, "StatusServlet", new com.ims.controller.StatusServlet());
            context.addServletMappingDecoded("/statuses", "StatusServlet");

            tomcat.start();
            System.out.println("✅ Server started successfully!");
            System.out.println("🔗 App URL: http://localhost:" + SERVER_PORT + CONTEXT_PATH+"/index.jsp");
            System.out.println("💡 Press Ctrl+C to stop the server.");

            tomcat.getServer().await();

        } catch (LifecycleException e) {
            System.err.println("❌ Failed to start Tomcat server: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("❌ Unexpected error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}