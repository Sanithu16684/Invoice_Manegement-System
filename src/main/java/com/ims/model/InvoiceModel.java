package com.ims.model;

import com.ims.entity.Invoice;
import com.ims.entity.Status;
import com.ims.util.HibernateUtil;
import jakarta.persistence.LockModeType;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.time.LocalDate;
import java.time.Year;
import java.util.List;

public class InvoiceModel {

    public List<Invoice> getAllInvoices() {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            return session.createQuery("SELECT i FROM Invoice i JOIN FETCH i.status ORDER BY i.id DESC", Invoice.class).list();
        } finally {
            session.close();
        }
    }


    public Invoice getInvoiceById(int id) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            return session.createQuery("SELECT i FROM Invoice i JOIN FETCH i.status WHERE i.id = :id", Invoice.class)
                    .setParameter("id", id)
                    .uniqueResult();
        } catch (Exception e) {
            System.err.println("Error fetching invoice by ID: " + e.getMessage());
            return null;
        } finally {
            session.close();
        }
    }

    public boolean deleteInvoice(int id) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction transaction = null;
        try {
            transaction = session.beginTransaction();
            Invoice invoice = session.get(Invoice.class, id);
            if (invoice != null) {
                session.remove(invoice);
                transaction.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw new RuntimeException("Error deleting invoice: " + e.getMessage(), e);
        } finally {
            session.close();
        }
    }

    public String[] generateNextInvoiceNumber() {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            int currentYear = Year.now().getValue();
            String yearPrefix = "INV-" + currentYear + "-";

            Query<Invoice> query = session.createQuery(
                    "FROM Invoice i WHERE i.invoiceNumber LIKE :pattern ORDER BY i.invoiceNumber DESC",
                    Invoice.class
            );
            query.setParameter("pattern", yearPrefix + "%");
            query.setMaxResults(1);

            Invoice lastInvoice = query.uniqueResult();

            String nextCode = "0001";
            String nextInvoiceNumber = yearPrefix + nextCode;

            if (lastInvoice != null) {
                String lastNumber = lastInvoice.getInvoiceNumber();
                String codePart = extractCodeFromInvoiceNumber(lastNumber);
                try {
                    int nextVal = Integer.parseInt(codePart) + 1;
                    nextCode = String.format("%04d", nextVal);
                    nextInvoiceNumber = yearPrefix + nextCode;
                } catch (NumberFormatException e) {
                    System.out.println("Warning: Could not parse last invoice number: " + lastNumber);
                }
            }

            return new String[]{nextInvoiceNumber, nextCode};

        } catch (Exception e) {
            throw new RuntimeException("Error generating invoice number: " + e.getMessage(), e);
        } finally {
            session.close();
        }
    }

    public Invoice findByInvoiceNumber(String invoiceNumber) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        try {
            Query<Invoice> query = session.createNamedQuery("Invoice.findByInvoiceNumber", Invoice.class);
            query.setParameter("invoiceNumber", invoiceNumber);
            return query.uniqueResult();
        } finally {
            session.close();
        }
    }

    public Status getOrCreateStatus(String statusValue) {
        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction transaction = null;
        try {
            transaction = session.beginTransaction();

            String statusToFind = (statusValue != null && !statusValue.trim().isEmpty())
                    ? statusValue.toUpperCase()
                    : "PENDING";

            Query<Status> statusQuery = session.createNamedQuery("Status.findByValue", Status.class);
            statusQuery.setParameter("value", statusToFind);
            Status statusEntity = statusQuery.uniqueResult();

            if (statusEntity == null) {
                statusEntity = new Status();
                statusEntity.setValue(statusToFind);
                session.persist(statusEntity);
            }

            transaction.commit();
            return statusEntity;
        } catch (Exception e) {
            if (transaction != null) {
                transaction.rollback();
            }
            throw e;
        } finally {
            session.close();
        }
    }

    private String extractCodeFromInvoiceNumber(String invoiceNumber) {
        if (invoiceNumber == null || invoiceNumber.trim().isEmpty()) {
            return "0001";
        }
        try {
            int lastDashIndex = invoiceNumber.lastIndexOf('-');
            if (lastDashIndex > 0 && lastDashIndex < invoiceNumber.length() - 1) {
                String codePart = invoiceNumber.substring(lastDashIndex + 1).trim();
                Integer.parseInt(codePart);
                return codePart;
            }
        } catch (Exception e) {
            System.out.println("Warning: Could not extract code from invoice number: " + invoiceNumber);
        }
        return "0001";
    }

    private Invoice findByInvoiceNumberInSession(Session session, String invoiceNumber) {
        Query<Invoice> query = session.createNamedQuery("Invoice.findByInvoiceNumber", Invoice.class);
        query.setParameter("invoiceNumber", invoiceNumber);
        return query.uniqueResult();
    }

    private Status getOrCreateStatusInSession(Session session, String statusValue) {
        String statusToFind = (statusValue != null && !statusValue.trim().isEmpty())
                ? statusValue.toUpperCase()
                : "PENDING";

        Query<Status> statusQuery = session.createNamedQuery("Status.findByValue", Status.class);
        statusQuery.setParameter("value", statusToFind);
        Status statusEntity = statusQuery.uniqueResult();

        if (statusEntity == null) {
            statusEntity = new Status();
            statusEntity.setValue(statusToFind);
            session.persist(statusEntity);
        }
        return statusEntity;
    }

    private String validatePhoneNumber(String phoneNumber) throws Exception {
        if (phoneNumber == null || phoneNumber.trim().isEmpty()) {
            throw new Exception("Customer phone number is required");
        }
        String cleaned = phoneNumber.trim();
        if (cleaned.length() > 50) {
            throw new Exception("Customer phone number is too long (maximum 50 characters). Provided: " + cleaned.length() + " characters");
        }
        return cleaned;
    }

    private String validateStringField(String value, String fieldName, int maxLength) throws Exception {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        if (trimmed.length() > maxLength) {
            throw new Exception(fieldName + " is too long (maximum " + maxLength + " characters). Provided: " + trimmed.length() + " characters");
        }
        return trimmed;
    }

    public Invoice saveInvoice(String invoiceNumber, String invoiceNumberRaw, String statusValue, String invoiceDate,
                               String dueDate, String customerName, String customerEmail,
                               String customerPhone, String itemsJson, double subtotal,
                               double tax, double total, String notes) throws Exception {

        if (invoiceNumber == null || invoiceNumber.trim().isEmpty()) {
            throw new Exception("Invoice number is required");
        }

        int currentYear = Year.now().getValue();
        String formattedInvoiceNumber;

        if (invoiceNumberRaw != null && !invoiceNumberRaw.trim().isEmpty()) {
            formattedInvoiceNumber = "INV-" + currentYear + "-" + invoiceNumberRaw.trim();
        } else {
            formattedInvoiceNumber = invoiceNumber.trim();
            if (!formattedInvoiceNumber.matches("^INV-\\d{4}-\\d+$")) {
                String numbersOnly = formattedInvoiceNumber.replaceAll("[^0-9]", "");
                if (!numbersOnly.isEmpty()) {
                    formattedInvoiceNumber = "INV-" + currentYear + "-" + numbersOnly;
                }
            }
        }

        invoiceNumber = formattedInvoiceNumber;

        if (customerName == null || customerName.trim().isEmpty()) {
            throw new Exception("Customer name is required");
        }
        customerName = validateStringField(customerName, "Customer name", 200);

        if (customerEmail == null || customerEmail.trim().isEmpty()) {
            throw new Exception("Customer email is required");
        }
        customerEmail = validateStringField(customerEmail, "Customer email", 200);

        customerPhone = validatePhoneNumber(customerPhone);

        if (invoiceDate == null || invoiceDate.trim().isEmpty()) {
            throw new Exception("Invoice date is required");
        }
        if (dueDate == null || dueDate.trim().isEmpty()) {
            throw new Exception("Due date is required");
        }

        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction transaction = null;

        try {
            transaction = session.beginTransaction();

            Query<Invoice> checkQuery = session.createNamedQuery("Invoice.findByInvoiceNumber", Invoice.class);
            checkQuery.setParameter("invoiceNumber", invoiceNumber);
            checkQuery.setLockMode(LockModeType.PESSIMISTIC_WRITE);
            Invoice existingInvoice = checkQuery.uniqueResult();

            if (existingInvoice != null) {
                transaction.rollback();
                throw new Exception("Invoice number already exists: " + invoiceNumber + ". Please refresh the page to get a new invoice number.");
            }

            Status statusEntity = getOrCreateStatusInSession(session, statusValue);

            Invoice invoice = new Invoice();
            invoice.setInvoiceNumber(invoiceNumber);
            invoice.setStatus(statusEntity);
            invoice.setInvoiceDate(LocalDate.parse(invoiceDate));
            invoice.setDueDate(LocalDate.parse(dueDate));
            invoice.setCustomerName(customerName);
            invoice.setCustomerEmail(customerEmail);
            invoice.setCustomerPhone(customerPhone);
            invoice.setItems(itemsJson);
            invoice.setSubtotal(subtotal);
            invoice.setTax(tax);
            invoice.setTotal(total);
            invoice.setNotes(notes);

            session.persist(invoice);
            transaction.commit();

            return invoice;

        } catch (org.hibernate.exception.ConstraintViolationException e) {
            if (transaction != null) transaction.rollback();
            throw new Exception("Invoice number already exists: " + invoiceNumber + ". This invoice number was already used.");
        } catch (jakarta.persistence.PersistenceException e) {
            if (transaction != null) transaction.rollback();
            if (e.getCause() instanceof org.hibernate.exception.ConstraintViolationException) {
                throw new Exception("Invoice number already exists: " + invoiceNumber + ". This invoice number was already used.");
            }
            throw e;
        } catch (Exception e) {
            if (transaction != null) transaction.rollback();
            throw e;
        } finally {
            session.close();
        }
    }

    public void updateInvoice(int id, String statusValue, String invoiceDate, String dueDate,
                              String customerName, String customerEmail, String customerPhone,
                              String itemsJson, double subtotal, double tax, double total, String notes) throws Exception {

        Session session = HibernateUtil.getSessionFactory().openSession();
        Transaction transaction = null;

        try {
            transaction = session.beginTransaction();

            Invoice invoice = session.get(Invoice.class, id);

            if (invoice == null) {
                throw new Exception("Invoice not found for ID: " + id);
            }
            Status statusEntity = getOrCreateStatusInSession(session, statusValue);
            invoice.setStatus(statusEntity);
            invoice.setInvoiceDate(LocalDate.parse(invoiceDate));
            invoice.setDueDate(LocalDate.parse(dueDate));
            invoice.setCustomerName(validateStringField(customerName, "Customer name", 200));

            if(customerEmail != null && !customerEmail.isEmpty()) {
                invoice.setCustomerEmail(validateStringField(customerEmail, "Customer email", 200));
            }
            if(customerPhone != null && !customerPhone.isEmpty()) {
                invoice.setCustomerPhone(validatePhoneNumber(customerPhone));
            }

            invoice.setItems(itemsJson);
            invoice.setSubtotal(subtotal);
            invoice.setTax(tax);
            invoice.setTotal(total);
            invoice.setNotes(notes);

            session.merge(invoice);
            transaction.commit();

        } catch (Exception e) {
            if (transaction != null) transaction.rollback();
            throw e;
        } finally {
            session.close();
        }
    }
}