<%--
  Created by IntelliJ IDEA.
  User: Sanithu-PC
  Date: 2/21/2026
  Time: 11:04 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Invoice</title>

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
                        <p class="text-xs text-gray-500">Edit invoice</p>
                    </div>
                </div>
                <div>
                    <a href="index.jsp" class="inline-flex items-center px-6 py-2.5 bg-gray-600 text-white font-semibold rounded-lg shadow-md hover:bg-gray-700 hover:shadow-xl transform transition duration-200">
                        <i class="fas fa-arrow-left mr-2"></i>
                        Back to Invoices
                    </a>
                </div>
            </div>
        </div>
    </nav>


    <div class="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8">

        <div class="mb-8">
            <div class="bg-white rounded-2xl shadow-xl p-8 border border-gray-100">
                <div class="flex items-center space-x-4">
                    <div class="bg-gradient-to-r from-amber-500 to-orange-600 p-4 rounded-2xl">
                        <i class="fas fa-edit text-white text-3xl"></i>
                    </div>
                    <div>
                        <h2 class="text-3xl font-bold bg-gradient-to-r from-indigo-600 to-purple-600 bg-clip-text text-transparent mb-1">Edit Invoice</h2>
                        <p class="text-gray-600">Update invoice details</p>
                    </div>
                </div>
            </div>
        </div>


        <div id="loading" class="bg-white rounded-2xl shadow-xl p-16 border border-gray-100">
            <div class="flex flex-col items-center justify-center">
                <div class="relative w-20 h-20">
                    <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-200 rounded-full"></div>
                    <div class="absolute top-0 left-0 w-full h-full border-8 border-indigo-600 rounded-full border-t-transparent animate-spin"></div>
                </div>
                <p class="mt-6 text-lg text-gray-600 font-medium">Loading invoice...</p>
            </div>
        </div>


        <form id="invoice-form" class="hidden bg-white rounded-2xl shadow-xl p-8 border border-gray-100">
            <input type="hidden" id="invoice_id">

            <div class="mb-8">
                <h3 class="text-xl font-bold text-indigo-600 mb-4 flex items-center">
                    <i class="fas fa-file-alt mr-2"></i>
                    Basic Information
                </h3>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label for="invoice_number" class="block text-sm font-semibold text-gray-700 mb-2">
                            <i class="fas fa-hashtag mr-1 text-indigo-500"></i>Invoice Number *
                        </label>
                        <input type="text" id="invoice_number" required
                               placeholder="INV-2025-001"
                               class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                    </div>
                    <div>
                        <label for="status" class="block text-sm font-semibold text-gray-700 mb-2">
                            <i class="fas fa-info-circle mr-1 text-indigo-500"></i>Status *
                        </label>
                        <select id="status" required
                                class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                            <option value="">Loading statuses...</option>
                        </select>
                    </div>
                </div>
            </div>


            <div class="mb-8">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <label for="invoice_date" class="block text-sm font-semibold text-gray-700 mb-2">
                            <i class="fas fa-calendar mr-1 text-indigo-500"></i>Invoice Date *
                        </label>
                        <input type="date" id="invoice_date" required
                               class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                    </div>
                    <div>
                        <label for="due_date" class="block text-sm font-semibold text-gray-700 mb-2">
                            <i class="fas fa-calendar-check mr-1 text-indigo-500"></i>Due Date *
                        </label>
                        <input type="date" id="due_date" required
                               class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                    </div>
                </div>
            </div>

            <div class="mb-8">
                <h3 class="text-xl font-bold text-indigo-600 mb-4 flex items-center">
                    <i class="fas fa-user-tie mr-2"></i>
                    Customer Information
                </h3>
                <div class="space-y-6">
                    <div>
                        <label for="customer_name" class="block text-sm font-semibold text-gray-700 mb-2">
                            <i class="fas fa-building mr-1 text-indigo-500"></i>Customer Name *
                        </label>
                        <input type="text" id="customer_name" required
                               placeholder="ABC Company Ltd"
                               class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div>
                            <label for="customer_email" class="block text-sm font-semibold text-gray-700 mb-2">
                                <i class="fas fa-envelope mr-1 text-indigo-500"></i>Customer Email
                            </label>
                            <input type="email" id="customer_email"
                                   placeholder="customer@example.com"
                                   class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                        </div>
                        <div>
                            <label for="customer_phone" class="block text-sm font-semibold text-gray-700 mb-2">
                                <i class="fas fa-phone mr-1 text-indigo-500"></i>Customer Phone
                            </label>
                            <input type="tel" id="customer_phone"
                                   placeholder="+94 11 234 5678"
                                   class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none">
                        </div>
                    </div>
                </div>
            </div>

            <div class="mb-8">
                <h3 class="text-xl font-bold text-indigo-600 mb-4 flex items-center">
                    <i class="fas fa-shopping-cart mr-2"></i>
                    Invoice Items
                </h3>
                <div class="overflow-x-auto rounded-lg border-2 border-gray-200">
                    <table class="w-full">
                        <thead>
                            <tr class="bg-gradient-to-r from-indigo-500 to-purple-600 text-white">
                                <th class="px-4 py-3 text-left text-sm font-bold" style="width: 40%;">Description</th>
                                <th class="px-4 py-3 text-center text-sm font-bold" style="width: 15%;">Quantity</th>
                                <th class="px-4 py-3 text-right text-sm font-bold" style="width: 20%;">Unit Price</th>
                                <th class="px-4 py-3 text-right text-sm font-bold" style="width: 20%;">Total</th>
                                <th class="px-4 py-3 text-center text-sm font-bold" style="width: 5%;"></th>
                            </tr>
                        </thead>
                        <tbody id="items-tbody" class="divide-y divide-gray-200">
                        </tbody>
                    </table>
                </div>
                <button type="button" onclick="addItem()"
                        class="mt-4 inline-flex items-center px-5 py-2.5 bg-gradient-to-r from-green-500 to-emerald-600 text-white font-semibold rounded-lg shadow-md hover:shadow-xl hover:scale-105 transform transition duration-200">
                    <i class="fas fa-plus mr-2"></i>
                    Add Item
                </button>
            </div>

            <div class="mb-8 bg-gradient-to-r from-indigo-50 to-purple-50 rounded-lg p-6 border-2 border-indigo-200">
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
                        <span class="font-bold text-lg text-indigo-700">Total:</span>
                        <span id="total-display" class="font-bold text-2xl text-indigo-700">Rs. 0.00</span>
                    </div>
                </div>
            </div>

            <div class="mb-8">
                <label for="notes" class="block text-sm font-semibold text-gray-700 mb-2">
                    <i class="fas fa-sticky-note mr-1 text-indigo-500"></i>Notes
                </label>
                <textarea id="notes" placeholder="Additional notes or terms..." rows="4"
                          class="w-full px-4 py-3 border-2 border-gray-300 rounded-lg focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200 transition duration-200 outline-none resize-none"></textarea>
            </div>

            <div class="flex flex-col sm:flex-row gap-4">
                <button type="submit"
                        class="flex-1 inline-flex items-center justify-center px-8 py-4 bg-gradient-to-r from-indigo-600 to-purple-600 text-white font-bold rounded-lg shadow-lg hover:shadow-xl hover:scale-105 transform transition duration-200">
                    <i class="fas fa-save mr-2"></i>
                    Update Invoice
                </button>
                <a href="index.jsp"
                   class="inline-flex items-center justify-center px-8 py-4 bg-gradient-to-r from-red-500 to-red-600 text-white font-bold rounded-lg shadow-lg hover:shadow-xl hover:scale-105 transform transition duration-200">
                    <i class="fas fa-times mr-2"></i>
                    Cancel
                </a>
            </div>
        </form>
    </div>

<script>
    window.contextPath = '${pageContext.request.contextPath}';
</script>

<script src="${pageContext.request.contextPath}/assets/js/edit_invoice.js"></script>
</body>
</html>





