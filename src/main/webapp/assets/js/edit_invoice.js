let itemCounter = 0;
let invoiceId = null;

window.onload = function() {
    const urlParams = new URLSearchParams(window.location.search);
    invoiceId = urlParams.get('id');

    if (!invoiceId) {
        Swal.fire({
            icon: 'error',
            title: 'Error',
            text: 'No invoice ID provided'
        }).then(() => {
            window.location.href = 'index.jsp';
        });
        return;
    }

    loadInvoice(invoiceId);
};

function loadInvoice(id) {
    fetch(window.contextPath + `/get-invoice?id=${id}`)
        .then(response => response.json())
        .then(data => {
            if (data.status === 'error') {
                Swal.fire({
                    icon: 'error',
                    title: 'Error',
                    text: data.message
                }).then(() => {
                    window.location.href = 'index.jsp';
                });
                return;
            }

            document.getElementById('invoice_id').value = data.id;
            document.getElementById('invoice_number').value = data.invoice_number;
            document.getElementById('customer_name').value = data.customer_name;
            document.getElementById('customer_email').value = data.customer_email || '';
            document.getElementById('customer_phone').value = data.customer_phone || '';
            document.getElementById('invoice_date').value = data.invoice_date;
            document.getElementById('due_date').value = data.due_date;
            loadStatusOptions(data.status);
            document.getElementById('notes').value = data.notes || '';

            let items = [];
            try {
                items = typeof data.items === 'string' ? JSON.parse(data.items) : data.items;
            } catch (e) {
                console.error("Error parsing items:", e);
            }

            if(items && items.length > 0) {
                items.forEach(item => {
                    addItem(item);
                });
            } else {
                addItem();
            }

            calculateTotals();

            document.getElementById('loading').classList.add('hidden');
            document.getElementById('invoice-form').classList.remove('hidden');
        })
        .catch(error => {
            console.error('Error:', error);
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: 'Failed to load invoice'
            }).then(() => {
                window.location.href = 'index.jsp';
            });
        });
}

function addItem(itemData = null) {
    itemCounter++;
    const tbody = document.getElementById('items-tbody');
    const row = document.createElement('tr');
    row.className = 'item-row bg-white hover:bg-gray-50';
    row.id = `item-${itemCounter}`;

    const description = itemData ? itemData.description : '';
    const quantity = itemData ? itemData.quantity : 1;
    const price = itemData ? itemData.unit_price : 0;

    row.innerHTML = `
    <td class="px-4 py-3">
      <input type="text" class="item-description w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none" value="${description}" placeholder="Item description" required>
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-quantity w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none text-center" value="${quantity}" min="1" required onchange="calculateTotals()">
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-price w-full px-3 py-2 border border-gray-300 rounded-md focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 outline-none text-right" value="${price}" min="0" step="0.01" required onchange="calculateTotals()">
    </td>
    <td class="px-4 py-3">
      <input type="number" class="item-total w-full px-3 py-2 border border-gray-200 rounded-md bg-gray-50 text-right font-semibold text-gray-700" value="0" readonly>
    </td>
    <td class="px-4 py-3 text-center">
      <button type="button" class="inline-flex items-center justify-center w-8 h-8 bg-red-500 text-white rounded-full hover:bg-red-600 transition duration-200 font-bold" onclick="removeItem(${itemCounter})" title="Remove item">×</button>
    </td>
  `;

    tbody.appendChild(row);
    if(itemData) {
        calculateTotals();
    }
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
        id: parseInt(document.getElementById('invoice_id').value),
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

    fetch(window.contextPath + '/update-invoice', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(invoiceData)
    })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success' || data.status === 'info') {
                Swal.fire({
                    icon: 'success',
                    title: 'Invoice Updated!',
                    text: 'The invoice has been updated successfully.',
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
                    text: data.message || 'Failed to update invoice'
                });
            }
        })
        .catch(error => {
            console.error('Error:', error);
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: 'Failed to update invoice. Please try again.'
            });
        });
});

function loadStatusOptions(selectedStatus) {
    fetch(window.contextPath + '/statuses')
        .then(response => response.json())
        .then(data => {
            const statusSelect = document.getElementById('status');
            statusSelect.innerHTML = '<option value="">Select Status</option>';

            if (data.success && data.statuses) {
                data.statuses.forEach(status => {
                    const option = document.createElement('option');
                    option.value = status.value.toLowerCase();
                    option.textContent = status.value.charAt(0).toUpperCase() + status.value.slice(1).toLowerCase();
                    statusSelect.appendChild(option);
                });
            } else {
                loadStatusEnumFallback();
            }

            if (selectedStatus) {
                statusSelect.value = selectedStatus.toLowerCase();
            }
        })
        .catch(error => {
            console.error('Error loading statuses:', error);
            loadStatusEnumFallback();
            if (selectedStatus) {
                document.getElementById('status').value = selectedStatus.toLowerCase();
            }
        });
}

function loadStatusEnumFallback() {
    const statusSelect = document.getElementById('status');
    statusSelect.innerHTML = '<option value="">Select Status</option>';
    const statuses = ['pending', 'paid', 'overdue', 'cancelled'];
    statuses.forEach(status => {
        const option = document.createElement('option');
        option.value = status;
        option.textContent = status.charAt(0).toUpperCase() + status.slice(1);
        statusSelect.appendChild(option);
    });
}