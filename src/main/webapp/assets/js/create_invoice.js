let itemCounter = 0;

window.onload = function() {

    const today = new Date().toISOString().split('T')[0];
    document.getElementById('invoice_date').value = today;

    const dueDate = new Date();
    dueDate.setFullYear(dueDate.getFullYear() + 1);
    document.getElementById('due_date').value = dueDate.toISOString().split('T')[0];


    loadStatusOptions();

    addItem();
};
function loadStatusOptions() {
    fetch(window.contextPath + '/statuses')
        .then(response => response.json())
        .then(data => {
            if (data.success && data.statuses) {
                const statusSelect = document.getElementById('status');
                statusSelect.innerHTML = '<option value="">Select Status</option>';

                data.statuses.forEach(status => {
                    const option = document.createElement('option');
                    option.value = status.value;
                    option.textContent = status.value;
                    statusSelect.appendChild(option);
                });
            } else {
                loadStatusEnumFallback();
            }
        })
        .catch(error => {
            console.error('Error loading statuses:', error);
            loadStatusEnumFallback();
        });
}

function loadStatusEnumFallback() {
    const statusSelect = document.getElementById('status');
    statusSelect.innerHTML = '<option value="">Select Status</option>';
    const statuses = ['PENDING', 'PAID', 'OVERDUE', 'CANCELED'];
    statuses.forEach(status => {
        const option = document.createElement('option');
        option.value = status;
        option.textContent = status;
        statusSelect.appendChild(option);
    });
}
function formatInvoiceNumber(input) {
    let value = input.value;
    let numbersOnly = value.replace(/[^0-9]/g, '');

    if (numbersOnly) {
        const currentYear = new Date().getFullYear();
        const formatted = 'INV-' + currentYear + '-' + numbersOnly;
        input.value = formatted;
        document.getElementById('invoice-number-status').textContent = 'Formatted: ' + formatted;
        document.getElementById('invoice-number-status').style.color = '#28a745';
    } else {
        document.getElementById('invoice-number-status').textContent = 'Enter a number (e.g., 01526)';
        document.getElementById('invoice-number-status').style.color = '#666';
    }
}

function addItem() {
    itemCounter++;
    const tbody = document.getElementById('items-tbody');
    const row = document.createElement('tr');
    row.className = 'item-row bg-white hover:bg-gray-50';
    row.id = `item-${itemCounter}`;

    row.innerHTML = `
    <td class="px-4 py-3">
      <input type="text" class="item-description w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none" placeholder="Item description" required>
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-quantity w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none text-center" value="1" min="1" required onchange="calculateTotals()">
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-price w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none text-right" value="0" min="0" step="0.01" required onchange="calculateTotals()">
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-total w-full px-3 py-2 border border-gray-200 rounded-md bg-gray-50 text-right font-semibold text-gray-700" value="0" readonly>
    </td>
    <td class="px-4 py-3 text-center">
      <button type="button" class="inline-flex items-center justify-center w-8 h-8 bg-red-500 text-white rounded-full hover:bg-red-600 transition duration-200 font-bold" onclick="removeItem(${itemCounter})" title="Remove item">×</button>
    </td>
    `;

    tbody.appendChild(row);
    calculateTotals();
}

function removeItem(id) {
    const row = document.getElementById(`item-${id}`);
    if (row) {
        row.remove();
        calculateTotals();
    }
}

function calculateTotals() {
    let subtotal = 0;
    const rows = document.querySelectorAll('.item-row');

    rows.forEach(row => {
        const quantity = parseFloat(row.querySelector('.item-quantity').value) || 0;
        const price = parseFloat(row.querySelector('.item-price').value) || 0;
        const total = quantity * price;

        row.querySelector('.item-total').value = total.toFixed(2);
        subtotal += total;
    });

    const tax = subtotal * 0.15;
    const total = subtotal + tax;

    document.getElementById('subtotal-display').textContent = `Rs. ${subtotal.toFixed(2)}`;
    document.getElementById('tax-display').textContent = `Rs. ${tax.toFixed(2)}`;
    document.getElementById('total-display').textContent = `Rs. ${total.toFixed(2)}`;
}

document.getElementById('invoice-form').addEventListener('submit', function(e) {
    e.preventDefault();

    const statusSelect = document.getElementById('status').value;

    if (!statusSelect || statusSelect.toLowerCase() === 'select') {
        Swal.fire({
            icon: 'warning',
            title: 'Missing Status',
            text: 'Please select a valid status for the invoice.'
        });
        return;
    }

    const items = [];
    const rows = document.querySelectorAll('.item-row');


    rows.forEach(row => {
        const description = row.querySelector('.item-description').value;
        const quantity = parseFloat(row.querySelector('.item-quantity').value);
        const unit_price = parseFloat(row.querySelector('.item-price').value);

        if (description && quantity && unit_price) {
            items.push({ description, quantity, unit_price });
        }
    });

    if (items.length === 0) {
        Swal.fire({
            icon: 'warning',
            title: 'No Items',
            text: 'Please add at least one item to the invoice.'
        });
        return;
    }

    const subtotal = items.reduce((sum, item) => sum + (item.quantity * item.unit_price), 0);
    const tax = subtotal * 0.15;
    const total = subtotal + tax;

    const invoiceData = {
        invoice_number: document.getElementById('invoice_number').value,
        customer_name: document.getElementById('customer_name').value,
        customer_email: document.getElementById('customer_email').value,
        customer_phone: document.getElementById('customer_phone').value,
        invoice_date: document.getElementById('invoice_date').value,
        due_date: document.getElementById('due_date').value,
        items: items,
        subtotal: subtotal,
        tax: tax,
        total: total,
        status: document.getElementById('status').value,
        notes: document.getElementById('notes').value
    };

    fetch(window.contextPath + '/create-invoice', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(invoiceData)
    })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                Swal.fire({
                    icon: 'success',
                    title: 'Invoice Created!',
                    text: 'The invoice has been created successfully.',
                    showConfirmButton: true,
                    confirmButtonText: 'View Invoices'
                }).then((result) => {
                    if (result.isConfirmed) {

                        window.location.href = 'index.jsp';
                    }
                });
            } else {
                Swal.fire({
                    icon: 'error',
                    title: 'Error',
                    text: data.message || 'Failed to create invoice'
                });
            }
        })
        .catch(error => {
            console.error('Error:', error);
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: 'Failed to create invoice. Please check the console.'
            });
        });
});