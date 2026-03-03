function loadInvoices() {
    fetch(window.contextPath + '/invoices')
        .then(response => response.json())
        .then(data => {
            const loading = document.getElementById('loading');
            const invoiceList = document.getElementById('invoice-list');
            const emptyState = document.getElementById('empty-state');
            const tbody = document.getElementById('invoices-tbody');

            loading.classList.add('hidden');

            if (data.length === 0) {
                emptyState.classList.remove('hidden');
            } else {
                invoiceList.classList.remove('hidden');
                tbody.innerHTML = '';

                data.forEach(invoice => {
                    const row = document.createElement('tr');
                    row.className = 'hover:bg-gray-50 transition duration-150';

                    let statusBadgeClass = 'px-3 py-1 rounded-full text-xs font-bold uppercase';
                    if (invoice.status === 'PAID') {
                        statusBadgeClass += ' bg-green-100 text-green-800';
                    } else if (invoice.status === 'PENDING') {
                        statusBadgeClass += ' bg-yellow-100 text-yellow-800';
                    } else if (invoice.status === 'OVERDUE') {
                        statusBadgeClass += ' bg-red-100 text-red-800';
                    } else if (invoice.status === 'CANCELED') {
                        statusBadgeClass += ' bg-gray-100 text-gray-800';
                    } else {
                        statusBadgeClass += ' bg-blue-100 text-blue-800';
                    }

                    const statusText = invoice.status.charAt(0).toUpperCase() + invoice.status.slice(1);

                    row.innerHTML = `
            <td class="px-6 py-4 whitespace-nowrap"><strong class="text-gray-900">${invoice.invoice_number}</strong></td>
            <td class="px-6 py-4 whitespace-nowrap text-gray-700">${invoice.customer_name}</td>
            <td class="px-6 py-4 whitespace-nowrap text-gray-600">${formatDate(invoice.invoice_date)}</td>
            <td class="px-6 py-4 whitespace-nowrap text-gray-600">${formatDate(invoice.due_date)}</td>
            <td class="px-6 py-4 whitespace-nowrap"><strong class="text-indigo-600">Rs. ${parseFloat(invoice.total).toFixed(2)}</strong></td>
            <td class="px-6 py-4 whitespace-nowrap"><span class="${statusBadgeClass}">${statusText}</span></td>
            <td class="px-6 py-4 whitespace-nowrap text-center">
              <div class="flex justify-center gap-2">
                <a href="invoice_details.jsp?id=${invoice.id}" 
                   class="inline-flex items-center px-3 py-1.5 bg-blue-500 text-white text-xs font-semibold rounded hover:bg-blue-600 transition duration-200"
                   title="View">
                  <i class="fas fa-eye"></i>
                </a>
                <a href="edit_invoice.jsp?id=${invoice.id}" 
                   class="inline-flex items-center px-3 py-1.5 bg-amber-500 text-white text-xs font-semibold rounded hover:bg-amber-600 transition duration-200"
                   title="Edit">
                  <i class="fas fa-edit"></i>
                </a>
                <button onclick="deleteInvoice(${invoice.id}, '${invoice.invoice_number}')" 
                        class="inline-flex items-center px-3 py-1.5 bg-red-500 text-white text-xs font-semibold rounded hover:bg-red-600 transition duration-200"
                        title="Delete">
                  <i class="fas fa-trash"></i>
                </button>
              </div>
            </td>
          `;

                    tbody.appendChild(row);
                });
            }
        })
        .catch(error => {
            console.error('Error loading invoices:', error);
            document.getElementById('loading').classList.add('hidden');
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: 'Failed to load invoices. Please try again.'
            });
        });
}

function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
    });
}

function deleteInvoice(id, invoiceNumber) {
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
                body: JSON.stringify({ id: id })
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
                        });
                        loadInvoices();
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

window.onload = loadInvoices;