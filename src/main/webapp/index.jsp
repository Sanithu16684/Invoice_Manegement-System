<%--
  Created by IntelliJ IDEA.
  User: Sanithu-PC
  Date: 2/21/2026
  Time: 10:58 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice Management - All Invoices</title>

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        primary: '#6366f1',
                        secondary: '#8b5cf6',
                    }
                }
            }
        }
    </script>
</head>
<body class="bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 min-h-screen">

    <nav class="bg-white shadow-lg border-b-4 border-indigo-500">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between items-center h-16">
                <div class="flex items-center space-x-3">
                    <div class="bg-gradient-to-r from-indigo-500 to-purple-600 p-2 rounded-lg">
                        <i class="fas fa-file-invoice text-white text-xl"></i>
                    </div>
                    <div>
                        <h1 class="text-xl font-bold text-gray-800">Invoice Management System</h1>
                        <p class="text-xs text-gray-500">Manage your invoices efficiently</p>
                    </div>
                </div>
                <div>
                    <a href="create_invoice.jsp" class="inline-flex items-center px-6 py-2.5 bg-gradient-to-r from-indigo-600 to-purple-600 text-white font-semibold rounded-lg shadow-md hover:shadow-xl hover:scale-105 transform transition duration-200">
                        <i class="fas fa-plus mr-2"></i>
                        Create New Invoice
                    </a>
                </div>
            </div>
        </div>
    </nav>


    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        <div class="mb-8">
            <div class="bg-white rounded-2xl shadow-xl p-8 border border-gray-100">
                <div class="flex items-center justify-between">
                    <div>
                        <h2 class="text-3xl font-bold bg-gradient-to-r from-indigo-600 to-purple-600 bg-clip-text text-transparent mb-2">All Invoices</h2>
                        <p class="text-gray-600">View and manage all your invoices in one place</p>
                    </div>
                    <div class="hidden md:block">
                        <div class="bg-gradient-to-r from-indigo-500 to-purple-600 p-4 rounded-2xl">
                            <i class="fas fa-receipt text-white text-4xl"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>


        <div id="loading" class="flex flex-col items-center justify-center py-20">
            <div class="relative w-24 h-24">
                <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-200 rounded-full"></div>
                <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-600 rounded-full border-t-transparent animate-spin"></div>
            </div>
            <p class="mt-6 text-lg text-gray-600 font-medium">Loading invoices...</p>
        </div>


        <div id="invoice-list" class="hidden">
            <div class="bg-white rounded-2xl shadow-xl overflow-hidden border border-gray-100">
                <div class="overflow-x-auto">
                    <table id="invoices-table" class="w-full">
                        <thead>
                            <tr class="bg-gradient-to-r from-indigo-600 to-purple-600 text-white">
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-hashtag mr-2"></i>Invoice #
                                </th>
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-user mr-2"></i>Customer
                                </th>
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-calendar mr-2"></i>Date
                                </th>
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-calendar-check mr-2"></i>Due Date
                                </th>
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-dollar-sign mr-2"></i>Total
                                </th>
                                <th class="px-6 py-4 text-left text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-info-circle mr-2"></i>Status
                                </th>
                                <th class="px-6 py-4 text-center text-sm font-bold uppercase tracking-wider">
                                    <i class="fas fa-cog mr-2"></i>Actions
                                </th>
                            </tr>
                        </thead>
                        <tbody id="invoices-tbody" class="bg-white divide-y divide-gray-200">
                        </tbody>
                    </table>
                </div>
            </div>
        </div>


        <div id="empty-state" class="hidden">
            <div class="bg-white rounded-2xl shadow-xl p-16 text-center border border-gray-100">
                <div class="mb-6">
                    <div class="inline-block bg-gradient-to-r from-indigo-100 to-purple-100 p-8 rounded-full">
                        <i class="fas fa-inbox text-6xl text-indigo-600"></i>
                    </div>
                </div>
                <h3 class="text-2xl font-bold text-gray-800 mb-3">No Invoices Found</h3>
                <p class="text-gray-600 mb-8 max-w-md mx-auto">Get started by creating your first invoice and watch your business grow!</p>
                <a href="create_invoice.jsp" class="inline-flex items-center px-8 py-3 bg-gradient-to-r from-indigo-600 to-purple-600 text-white font-semibold rounded-lg shadow-lg hover:shadow-xl hover:scale-105 transform transition duration-200">
                    <i class="fas fa-plus-circle mr-2"></i>
                    Create Your First Invoice
                </a>
            </div>
        </div>
    </div>

<script>
    window.contextPath = '${pageContext.request.contextPath}';
</script>

<script src="${pageContext.request.contextPath}/assets/js/index.js"></script>


</body>
</html>
