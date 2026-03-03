<%--
  Created by IntelliJ IDEA.
  User: Sanithu-PC
  Date: 2/21/2026
  Time: 11:07 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice Details</title>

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
    <style>
        @media print {
            nav, .action-buttons, .no-print { display: none !important; }
            body { background: white !important; }
        }
    </style>
</head>
<body class="bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 min-h-screen">

    <nav class="bg-white shadow-lg border-b-4 border-indigo-500 no-print">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between items-center h-16">
                <div class="flex items-center space-x-3">
                    <div class="bg-gradient-to-r from-indigo-500 to-purple-600 p-2 rounded-lg">
                        <i class="fas fa-file-invoice text-white text-xl"></i>
                    </div>
                    <div>
                        <h1 class="text-xl font-bold text-gray-800">Invoice Management System</h1>
                        <p class="text-xs text-gray-500">Invoice details</p>
                    </div>
                </div>
                <div class="flex gap-3">
                    <a href="index.jsp" class="inline-flex items-center px-6 py-2.5 bg-gray-600 text-white font-semibold rounded-lg shadow-md hover:bg-gray-700 hover:shadow-xl transform transition duration-200">
                        <i class="fas fa-arrow-left mr-2"></i>
                        Back to Invoices
                    </a>
                    <button onclick="window.print()" class="inline-flex items-center px-6 py-2.5 bg-gradient-to-r from-indigo-600 to-purple-600 text-white font-semibold rounded-lg shadow-md hover:shadow-xl hover:scale-105 transform transition duration-200">
                        <i class="fas fa-print mr-2"></i>
                        Print
                    </button>
                </div>
            </div>
        </div>
    </nav>


    <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        <div id="loading" class="bg-white rounded-2xl shadow-xl p-16 border border-gray-100">
            <div class="flex flex-col items-center justify-center">
                <div class="relative w-20 h-20">
                    <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-200 rounded-full"></div>
                    <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-600 rounded-full border-t-transparent animate-spin"></div>
                </div>
                <p class="mt-6 text-lg text-gray-600 font-medium">Loading invoice...</p>
            </div>
        </div>

        <div id="invoice-detail" class="hidden bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden">

            <div class="bg-gradient-to-r from-indigo-600 to-purple-600 p-8 text-white">
                <div class="flex justify-between items-start">
                    <div>
                        <h2 class="text-4xl font-bold mb-2">INVOICE</h2>
                        <h3 id="invoice-number" class="text-2xl font-semibold mb-2"></h3>
                        <p class="text-indigo-100 flex items-center">
                            <i class="fas fa-calendar-alt mr-2"></i>
                            Created: <span id="created-date" class="ml-1"></span>
                        </p>
                    </div>
                    <div>
                        <span id="status-badge" class="inline-block px-6 py-2 rounded-full text-sm font-bold shadow-lg"></span>
                    </div>
                </div>
            </div>

            <div class="p-8">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-8 mb-8">
                    <div class="bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl p-6 border-2 border-indigo-200">
                        <h3 class="text-lg font-bold text-indigo-700 mb-4 flex items-center">
                            <i class="fas fa-file-invoice mr-2"></i>
                            Invoice Information
                        </h3>
                        <div class="space-y-3">
                            <div class="flex justify-between items-center">
                                <span class="text-gray-600 font-medium flex items-center">
                                    <i class="fas fa-calendar mr-2 text-indigo-500"></i>Invoice Date:
                                </span>
                                <span id="invoice-date" class="font-semibold text-gray-800"></span>
                            </div>
                            <div class="flex justify-between items-center">
                                <span class="text-gray-600 font-medium flex items-center">
                                    <i class="fas fa-calendar-check mr-2 text-indigo-500"></i>Due Date:
                                </span>
                                <span id="due-date" class="font-semibold text-gray-800"></span>
                            </div>
                        </div>
                    </div>

                    <div class="bg-gradient-to-br from-purple-50 to-pink-50 rounded-xl p-6 border-2 border-purple-200">
                        <h3 class="text-lg font-bold text-purple-700 mb-4 flex items-center">
                            <i class="fas fa-user-tie mr-2"></i>
                            Customer Information
                        </h3>
                        <div class="space-y-3">
                            <div>
                                <span class="text-gray-600 text-sm font-medium flex items-center mb-1">
                                    <i class="fas fa-building mr-2 text-purple-500"></i>Name:
                                </span>
                                <span id="customer-name" class="font-semibold text-gray-800 block"></span>
                            </div>
                            <div>
                                <span class="text-gray-600 text-sm font-medium flex items-center mb-1">
                                    <i class="fas fa-envelope mr-2 text-purple-500"></i>Email:
                                </span>
                                <span id="customer-email" class="font-semibold text-gray-800 block"></span>
                            </div>
                            <div>
                                <span class="text-gray-600 text-sm font-medium flex items-center mb-1">
                                    <i class="fas fa-phone mr-2 text-purple-500"></i>Phone:
                                </span>
                                <span id="customer-phone" class="font-semibold text-gray-800 block"></span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="mb-8">
                    <h3 class="text-xl font-bold text-indigo-700 mb-4 flex items-center">
                        <i class="fas fa-box-open mr-2"></i>
                        Invoice Items
                    </h3>
                    <div class="overflow-x-auto rounded-lg border-2 border-gray-200 shadow-md">
                        <table class="w-full">
                            <thead>
                                <tr class="bg-gradient-to-r from-indigo-600 to-purple-600 text-white">
                                    <th class="px-6 py-4 text-left text-sm font-bold">Description</th>
                                    <th class="px-6 py-4 text-center text-sm font-bold">Quantity</th>
                                    <th class="px-6 py-4 text-right text-sm font-bold">Unit Price</th>
                                    <th class="px-6 py-4 text-right text-sm font-bold">Total</th>
                                </tr>
                            </thead>
                            <tbody id="items-tbody" class="divide-y divide-gray-200 bg-white">
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="mb-8">
                    <div class="bg-gradient-to-r from-indigo-50 to-purple-50 rounded-xl p-6 border-2 border-indigo-200 max-w-md ml-auto">
                        <h3 class="text-lg font-bold text-indigo-700 mb-4">Invoice Summary</h3>
                        <div class="space-y-3">
                            <div class="flex justify-between items-center text-gray-700">
                                <span class="font-medium">Subtotal:</span>
                                <span id="subtotal-display" class="font-semibold text-lg">Rs. 0.00</span>
                            </div>
                            <div class="flex justify-between items-center text-gray-700">
                                <span class="font-medium">Tax (15%):</span>
                                <span id="tax-display" class="font-semibold text-lg">Rs. 0.00</span>
                            </div>
                            <div class="border-t-2 border-indigo-300 pt-3 flex justify-between items-center">
                                <span class="font-bold text-lg text-indigo-700">Total Amount:</span>
                                <span id="total-display" class="font-bold text-2xl text-indigo-700">Rs. 0.00</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div id="notes-section" class="mb-8 hidden">
                    <div class="bg-amber-50 rounded-xl p-6 border-2 border-amber-200">
                        <h3 class="text-lg font-bold text-amber-700 mb-3 flex items-center">
                            <i class="fas fa-sticky-note mr-2"></i>
                            Notes
                        </h3>
                        <p id="notes-content" class="text-gray-700 leading-relaxed"></p>
                    </div>
                </div>

                <div class="action-buttons flex flex-col sm:flex-row gap-4 no-print">
                    <a id="edit-link" href="#"
                       class="flex-1 inline-flex items-center justify-center px-8 py-4 bg-gradient-to-r from-amber-500 to-orange-600 text-white font-bold rounded-lg shadow-lg hover:shadow-xl hover:scale-105 transform transition duration-200">
                        <i class="fas fa-edit mr-2"></i>
                        Edit Invoice
                    </a>
                    <button id="delete-btn" onclick="deleteInvoice()"
                            class="flex-1 inline-flex items-center justify-center px-8 py-4 bg-gradient-to-r from-red-500 to-red-600 text-white font-bold rounded-lg shadow-lg hover:shadow-xl hover:scale-105 transform transition duration-200">
                        <i class="fas fa-trash-alt mr-2"></i>
                        Delete Invoice
                    </button>
                </div>
            </div>
        </div>
    </div>

<script>
    window.contextPath = '${pageContext.request.contextPath}';
</script>

<script src="${pageContext.request.contextPath}/assets/js/invoice_details.js"></script>
</body>
</html>


