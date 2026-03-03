let currentInvoiceId = null;

window.onload = function() {
    const urlParams = new URLSearchParams(window.location.search);
    currentInvoiceId = urlParams.get('id');

    if (!currentInvoiceId) {
        Swal.fire({
            icon: 'error',
            title: 'Error',
            text: 'No invoice ID provided'
        }).then(() => {
            window.location.href = 'index.jsp';
        });
        return;
    }

    loadInvoice(currentInvoiceId);
};

// Load invoice data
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

            // Populate invoice details
            document.getElementById('invoice-number').textContent = data.invoice_number;

            // created_at නැත්නම් invoice_date එකම පෙන්නමු (දැනට)
            const createdDate = data.created_at ? formatDateTime(data.created_at) : formatDate(data.invoice_date);
            document.getElementById('created-date').textContent = createdDate;

            document.getElementById('invoice-date').textContent = formatDate(data.invoice_date);
            document.getElementById('due-date').textContent = formatDate(data.due_date);

            document.getElementById('customer-name').textContent = data.customer_name;
            document.getElementById('customer-email').textContent = data.customer_email || 'N/A';
            document.getElementById('customer-phone').textContent = data.customer_phone || 'N/A';

            const statusBadge = document.getElementById('status-badge');
            const statusText = data.status.charAt(0).toUpperCase() + data.status.slice(1);

            let statusBadgeClass = 'px-4 py-2 rounded-full text-sm font-bold uppercase';
            if (data.status === 'PAID') {
                statusBadgeClass += ' bg-green-500 text-white';
            } else if (data.status === 'PENDING') {
                statusBadgeClass += ' bg-yellow-500 text-white';
            } else if (data.status === 'OVERDUE') {
                statusBadgeClass += ' bg-red-500 text-white';
            } else if (data.status === 'CANCELED') {
                statusBadgeClass += ' bg-gray-500 text-white';
            } else {
                statusBadgeClass += ' bg-blue-500 text-white';
            }

            statusBadge.className = statusBadgeClass;
            statusBadge.textContent = statusText;

            let items = [];
            try {
                items = typeof data.items === 'string' ? JSON.parse(data.items) : data.items;
            } catch (e) {
                console.error("Error parsing items:", e);
            }

            const tbody = document.getElementById('items-tbody');
            tbody.innerHTML = '';

            if (items && items.length > 0) {
                items.forEach(item => {
                    const row = document.createElement('tr');
                    row.className = 'hover:bg-gray-50 transition duration-150';
                    const itemTotal = item.quantity * item.unit_price;

                    row.innerHTML = `
            <td class="px-6 py-4 text-gray-800">${item.description}</td>
            <td class="px-6 py-4 text-center text-gray-700">${item.quantity}</td>
            <td class="px-6 py-4 text-right text-gray-700">Rs. ${parseFloat(item.unit_price).toFixed(2)}</td>
            <td class="px-6 py-4 text-right"><strong class="text-indigo-600">Rs. ${itemTotal.toFixed(2)}</strong></td>
          `;

                    tbody.appendChild(row);
                });
            } else {
                const row = document.createElement('tr');
                row.innerHTML = `<td colspan="4" class="px-6 py-8 text-center text-gray-500">No items found</td>`;
                tbody.appendChild(row);
            }

            document.getElementById('subtotal-display').textContent = `Rs. ${parseFloat(data.subtotal).toFixed(2)}`;
            document.getElementById('tax-display').textContent = `Rs. ${parseFloat(data.tax).toFixed(2)}`;
            document.getElementById('total-display').textContent = `Rs. ${parseFloat(data.total).toFixed(2)}`;

            if (data.notes && data.notes.trim() !== '') {
                document.getElementById('notes-section').style.display = 'block';
                document.getElementById('notes-content').textContent = data.notes;
            }

            document.getElementById('edit-link').href = `edit_invoice.jsp?id=${data.id}`;

            document.getElementById('loading').classList.add('hidden');
            document.getElementById('invoice-detail').classList.remove('hidden');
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

function formatDate(dateString) {
    if(!dateString) return 'N/A';
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    });
}

function formatDateTime(dateString) {
    if(!dateString) return 'N/A';
    const date = new Date(dateString);
    return date.toLocaleString('en-US', {
        year: 'numeric',
        month: 'long',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    });
}

function deleteInvoice() {
    const invoiceNumber = document.getElementById('invoice-number').textContent;

    Swal.fire({
        title: 'Are you sure?',
        text: `Do you want to delete invoice ${invoiceNumber}?`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#f44336',
        cancelButtonColor: '#666',
        confirmButtonText: 'Yes, delete it!',
        cancelButtonText: 'Cancel'
    }).then((result) => {
        if (result.isConfirmed) {
            fetch(window.contextPath + '/delete-invoice', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id: currentInvoiceId })
            })
                .then(response => response.json())
                .then(data => {
                    if (data.status === 'success') {
                        Swal.fire({
                            icon: 'success',
                            title: 'Deleted!',
                            text: 'Invoice has been deleted.',
                            timer: 2000,
                            showConfirmButton: false
                        }).then(() => {
                            window.location.href = 'index.jsp';
                        });
                    } else {
                        Swal.fire({
                            icon: 'error',
                            title: 'Error',
                            text: data.message || 'Failed to delete invoice'
                        });
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    Swal.fire({
                        icon: 'error',
                        title: 'Error',
                        text: 'Failed to delete invoice. Please try again.'
                    });
                });
        }
    });
}