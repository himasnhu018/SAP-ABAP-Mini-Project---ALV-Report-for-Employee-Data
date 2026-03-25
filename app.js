// ================================================================
// SAP ABAP ALV Report UI — app.js
// Full interactivity: data, filtering, sorting, popup, export
// ================================================================

// ─── SAMPLE DATA (mirrors ZEMPLOYEE_DATA) ───────────────────────
const EMPLOYEES = [
  { emp_id: '00000001', emp_name: 'Aarav Sharma',        department: 'IT',    designation: 'Senior ABAP Developer',     salary: 85000, salary_curr: 'INR', join_date: '2019-06-15' },
  { emp_id: '00000002', emp_name: 'Priya Mehta',         department: 'HR',    designation: 'HR Manager',                salary: 75000, salary_curr: 'INR', join_date: '2017-03-22' },
  { emp_id: '00000003', emp_name: 'Rohan Verma',         department: 'FIN',   designation: 'Financial Analyst',         salary: 70000, salary_curr: 'INR', join_date: '2020-11-01' },
  { emp_id: '00000004', emp_name: 'Sneha Iyer',          department: 'SALES', designation: 'Sales Executive',           salary: 55000, salary_curr: 'INR', join_date: '2021-08-01' },
  { emp_id: '00000005', emp_name: 'Vikram Singh',        department: 'OPS',   designation: 'Operations Head',           salary: 95000, salary_curr: 'INR', join_date: '2015-02-10' },
  { emp_id: '00000006', emp_name: 'Divya Nair',          department: 'LEGAL', designation: 'Legal Advisor',             salary: 80000, salary_curr: 'INR', join_date: '2018-09-03' },
  { emp_id: '00000007', emp_name: 'Karthik Reddy',       department: 'IT',    designation: 'SAP Basis Consultant',      salary: 90000, salary_curr: 'INR', join_date: '2016-12-25' },
  { emp_id: '00000008', emp_name: 'Meena Pillai',        department: 'ADMIN', designation: 'Office Administrator',      salary: 45000, salary_curr: 'INR', join_date: '2022-01-15' },
  { emp_id: '00000009', emp_name: 'Ankit Joshi',         department: 'IT',    designation: 'ABAP Developer',            salary: 72000, salary_curr: 'INR', join_date: '2020-07-06' },
  { emp_id: '00000010', emp_name: 'Neha Gupta',          department: 'HR',    designation: 'Talent Acquisition Lead',   salary: 68000, salary_curr: 'INR', join_date: '2019-04-20' },
  { emp_id: '00000011', emp_name: 'Suresh Kumar',        department: 'FIN',   designation: 'Senior Accountant',         salary: 65000, salary_curr: 'INR', join_date: '2013-08-30' },
  { emp_id: '00000012', emp_name: 'Pooja Patel',         department: 'SALES', designation: 'Regional Sales Manager',    salary: 88000, salary_curr: 'INR', join_date: '2018-06-15' },
  { emp_id: '00000013', emp_name: 'Rahul Bose',          department: 'OPS',   designation: 'Supply Chain Analyst',      salary: 62000, salary_curr: 'INR', join_date: '2021-12-04' },
  { emp_id: '00000014', emp_name: 'Aishwarya Choudhary', department: 'LEGAL', designation: 'Compliance Officer',        salary: 73000, salary_curr: 'INR', join_date: '2017-07-11' },
  { emp_id: '00000015', emp_name: 'Manish Trivedi',      department: 'ADMIN', designation: 'Executive Assistant',       salary: 48000, salary_curr: 'INR', join_date: '2023-03-01' },
];

// ─── STATE ──────────────────────────────────────────────────────
let state = {
  data: [...EMPLOYEES],         // current displayed dataset
  sortField: 'department',      // active sort column
  sortDir: { department: 'asc', salary: 'desc' }, // multi-column state
  activeDepts: new Set(['ALL']),
  searchText: '',
};

// ─── INIT ───────────────────────────────────────────────────────
document.addEventListener('DOMContentLoaded', () => {
  updateClock();
  setInterval(updateClock, 1000);
  updateHeroStats();
  renderTable(state.data);
});

// ─── CLOCK ──────────────────────────────────────────────────────
function updateClock() {
  const el = document.getElementById('sapTime');
  if (!el) return;
  const now = new Date();
  el.textContent = now.toLocaleTimeString('en-IN', { hour12: false });
}

// ─── HERO STATS ─────────────────────────────────────────────────
function updateHeroStats() {
  const avg = Math.round(EMPLOYEES.reduce((s, e) => s + e.salary, 0) / EMPLOYEES.length);
  const depts = new Set(EMPLOYEES.map(e => e.department)).size;
  document.getElementById('totalCount').textContent = EMPLOYEES.length;
  document.getElementById('deptCount').textContent = depts;
  document.getElementById('avgSalary').textContent = formatSalary(avg);
}

// ─── FORMAT HELPERS ─────────────────────────────────────────────
function formatSalary(n) {
  return '₹' + n.toLocaleString('en-IN');
}

function formatDate(d) {
  // d is YYYY-MM-DD
  const [y, m, day] = d.split('-');
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return `${parseInt(day, 10)}-${months[parseInt(m, 10) - 1]}-${y}`;
}

function getInitials(name) {
  return name.split(' ').slice(0, 2).map(n => n[0]).join('').toUpperCase();
}

// ─── DEPT CHIP TOGGLE ───────────────────────────────────────────
function toggleDept(chip) {
  const dept = chip.dataset.dept;
  const chips = document.querySelectorAll('.dept-chip');

  if (dept === 'ALL') {
    state.activeDepts = new Set(['ALL']);
    chips.forEach(c => c.classList.toggle('active', c.dataset.dept === 'ALL'));
    return;
  }

  // Remove ALL from selection
  state.activeDepts.delete('ALL');
  document.querySelector('[data-dept="ALL"]').classList.remove('active');

  if (chip.classList.contains('active')) {
    chip.classList.remove('active');
    state.activeDepts.delete(dept);
  } else {
    chip.classList.add('active');
    state.activeDepts.add(dept);
  }

  // If nothing selected, revert to ALL
  if (state.activeDepts.size === 0) {
    state.activeDepts = new Set(['ALL']);
    document.querySelector('[data-dept="ALL"]').classList.add('active');
  }
}

// ─── SELECTION SCREEN TOGGLE ────────────────────────────────────
function toggleSelection() {
  const body = document.getElementById('selectionBody');
  const btn  = document.getElementById('collapseSelBtn');
  const isHidden = body.style.display === 'none';
  body.style.display = isHidden ? '' : 'none';
  btn.textContent = isHidden ? '▲ Collapse' : '▼ Expand';
}

// ─── EXECUTE REPORT ─────────────────────────────────────────────
function executeReport() {
  const btn = document.getElementById('executeBtn');
  btn.textContent = '⏳ Executing…';
  btn.disabled = true;

  // Simulate SAP execution delay
  setTimeout(() => {
    const valid = validateSelectionScreen();
    if (!valid) {
      btn.innerHTML = '<span class="btn-icon">▶</span> Execute (F8)';
      btn.disabled = false;
      return;
    }

    const filtered = applyFilters();
    state.data = filtered;
    renderTable(filtered);
    updateALVStats(filtered);

    btn.innerHTML = '<span class="btn-icon">▶</span> Execute (F8)';
    btn.disabled = false;
    showToast(`✓ ${filtered.length} record(s) returned`);
  }, 600);
}

// ─── VALIDATION (AT SELECTION-SCREEN) ───────────────────────────
function validateSelectionScreen() {
  let valid = true;

  const salFrom = parseFloat(document.getElementById('salFrom').value);
  const salTo   = parseFloat(document.getElementById('salTo').value);
  const salErr  = document.getElementById('salError');

  if (!isNaN(salFrom) && !isNaN(salTo) && salFrom > salTo) {
    salErr.classList.remove('hidden');
    valid = false;
  } else {
    salErr.classList.add('hidden');
  }

  const dateFrom = document.getElementById('dateFrom').value;
  const dateTo   = document.getElementById('dateTo').value;
  const dateErr  = document.getElementById('dateError');

  if (dateFrom && dateTo && dateFrom > dateTo) {
    dateErr.classList.remove('hidden');
    valid = false;
  } else {
    dateErr.classList.add('hidden');
  }

  return valid;
}

// ─── APPLY FILTERS ──────────────────────────────────────────────
function applyFilters() {
  const salFrom  = parseFloat(document.getElementById('salFrom').value);
  const salTo    = parseFloat(document.getElementById('salTo').value);
  const dateFrom = document.getElementById('dateFrom').value;
  const dateTo   = document.getElementById('dateTo').value;
  const search   = state.searchText.toLowerCase();

  return EMPLOYEES.filter(emp => {
    // Dept filter (SO_DEPT)
    if (!state.activeDepts.has('ALL') && !state.activeDepts.has(emp.department)) return false;

    // Salary filter (SO_SAL)
    if (!isNaN(salFrom) && emp.salary < salFrom) return false;
    if (!isNaN(salTo)   && emp.salary > salTo)   return false;

    // Date filter (SO_DATE)
    if (dateFrom && emp.join_date < dateFrom) return false;
    if (dateTo   && emp.join_date > dateTo)   return false;

    // Global search
    if (search) {
      const hay = `${emp.emp_id} ${emp.emp_name} ${emp.department} ${emp.designation}`.toLowerCase();
      if (!hay.includes(search)) return false;
    }

    return true;
  });
}

// ─── RESET FILTERS ──────────────────────────────────────────────
function resetFilters() {
  document.getElementById('salFrom').value  = '';
  document.getElementById('salTo').value    = '';
  document.getElementById('dateFrom').value = '';
  document.getElementById('dateTo').value   = '';
  document.getElementById('globalSearch').value = '';
  state.searchText = '';
  document.getElementById('salError').classList.add('hidden');
  document.getElementById('dateError').classList.add('hidden');

  // Reset dept chips
  state.activeDepts = new Set(['ALL']);
  document.querySelectorAll('.dept-chip').forEach(c => {
    c.classList.toggle('active', c.dataset.dept === 'ALL');
  });

  state.data = [...EMPLOYEES];
  renderTable(state.data);
  updateALVStats(state.data);
  showToast('Filters cleared');
}

// ─── GLOBAL SEARCH ──────────────────────────────────────────────
function filterSearch() {
  state.searchText = document.getElementById('globalSearch').value;
  const filtered = applyFilters();
  state.data = filtered;
  renderTable(filtered);
  updateALVStats(filtered);
}

// ─── SORTING ────────────────────────────────────────────────────
let sortState = { field: 'department', dir: 'asc', secondary: { field: 'salary', dir: 'desc' } };

function sortBy(field) {
  // Toggle direction if same field, else reset to asc
  if (sortState.field === field) {
    sortState.dir = sortState.dir === 'asc' ? 'desc' : 'asc';
  } else {
    sortState.secondary = { field: sortState.field, dir: sortState.dir };
    sortState.field = field;
    sortState.dir = 'asc';
  }

  const sorted = [...state.data].sort((a, b) => {
    let cmp = compareValues(a[field], b[field]);
    if (cmp === 0 && sortState.secondary) {
      cmp = compareValues(a[sortState.secondary.field], b[sortState.secondary.field]);
      if (sortState.secondary.dir === 'desc') cmp = -cmp;
    }
    return sortState.dir === 'asc' ? cmp : -cmp;
  });

  state.data = sorted;
  renderTable(sorted);
  updateSortArrows(field, sortState.dir);

  const dirSymbol = sortState.dir === 'asc' ? '↑' : '↓';
  document.getElementById('sortInfo').textContent =
    `Sorted by: ${field.replace('_', ' ')} ${dirSymbol}`;
}

function compareValues(a, b) {
  if (typeof a === 'number') return a - b;
  return String(a).localeCompare(String(b));
}

function updateSortArrows(activeField, dir) {
  const allFields = ['emp_id', 'emp_name', 'department', 'designation', 'salary', 'join_date'];
  allFields.forEach(f => {
    const el  = document.getElementById(`sa-${f}`);
    const el2 = document.getElementById(`sa2-${f}`);
    const arrow = f === activeField ? (dir === 'asc' ? '↑' : '↓') : '↕';
    if (el)  el.textContent  = arrow;
    if (el2) el2.textContent = arrow;
  });
}

// ─── RENDER TABLE ───────────────────────────────────────────────
function renderTable(data) {
  const tbody  = document.getElementById('alvBody');
  const noData = document.getElementById('noData');
  const table  = document.getElementById('alvTable');

  tbody.innerHTML = '';

  if (data.length === 0) {
    noData.classList.remove('hidden');
    table.style.display = 'none';
    return;
  }

  noData.classList.add('hidden');
  table.style.display = '';

  data.forEach((emp, idx) => {
    const tr = document.createElement('tr');
    tr.style.animationDelay = `${idx * 0.03}s`;

    tr.innerHTML = `
      <td class="row-idx">${idx + 1}</td>
      <td>
        <span class="empid-cell" onclick="showPopup('${emp.emp_id}')" title="Click to view details (Hotspot)">
          ${emp.emp_id}
        </span>
      </td>
      <td>${escHtml(emp.emp_name)}</td>
      <td><span class="dept-badge dept-${emp.department}">${emp.department}</span></td>
      <td>${escHtml(emp.designation)}</td>
      <td class="salary-cell">${formatSalary(emp.salary)}</td>
      <td class="date-cell">${formatDate(emp.join_date)}</td>
      <td style="text-align:center">
        <button class="view-btn" onclick="showPopup('${emp.emp_id}')">⤤ Details</button>
      </td>
    `;
    tbody.appendChild(tr);
  });

  updateALVStats(data);
}

function escHtml(str) {
  return str.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
}

// ─── UPDATE ALV STATS ───────────────────────────────────────────
function updateALVStats(data) {
  document.getElementById('dispCount').textContent = data.length;
  const total = data.reduce((s, e) => s + e.salary, 0);
  document.getElementById('totalSalary').textContent = data.length ? formatSalary(total) : '—';
  document.getElementById('alvSubtitle').textContent =
    `CL_SALV_TABLE · ZEMPLOYEE_DATA · ${data.length} of ${EMPLOYEES.length} records`;
}

// ─── POPUP (HOTSPOT CLICK → lcl_event_handler) ──────────────────
function showPopup(empId) {
  const emp = EMPLOYEES.find(e => e.emp_id === empId);
  if (!emp) return;

  document.getElementById('popupName').textContent    = emp.emp_name;
  document.getElementById('popupDesig').textContent   = emp.designation;
  document.getElementById('popupAvatar').textContent  = getInitials(emp.emp_name);
  document.getElementById('pEmpId').textContent       = emp.emp_id;
  document.getElementById('pDept').textContent        = emp.department;
  document.getElementById('pSalary').textContent      = formatSalary(emp.salary);
  document.getElementById('pDate').textContent        = formatDate(emp.join_date);
  document.getElementById('pCurr').textContent        = emp.salary_curr;

  // Random gradient for avatar per employee
  const gradients = [
    'linear-gradient(135deg,#0070f3,#00c8b4)',
    'linear-gradient(135deg,#a855f7,#ec4899)',
    'linear-gradient(135deg,#f97316,#facc15)',
    'linear-gradient(135deg,#00c8b4,#0070f3)',
    'linear-gradient(135deg,#ec4899,#a855f7)',
    'linear-gradient(135deg,#facc15,#f97316)',
    'linear-gradient(135deg,#0070f3,#a855f7)',
  ];
  const idx = parseInt(emp.emp_id, 10) % gradients.length;
  document.getElementById('popupAvatar').style.background = gradients[idx];

  document.getElementById('popupOverlay').classList.remove('hidden');
  document.body.style.overflow = 'hidden';
}

function closePopup(event) {
  if (event && event.target !== document.getElementById('popupOverlay')) return;
  document.getElementById('popupOverlay').classList.add('hidden');
  document.body.style.overflow = '';
}

// Close popup with Escape key
document.addEventListener('keydown', e => {
  if (e.key === 'Escape') closePopup(null);
});

// ─── EXPORT TO CSV ──────────────────────────────────────────────
function exportCSV() {
  const headers = ['EMP_ID','EMP_NAME','DEPARTMENT','DESIGNATION','SALARY','SALARY_CURR','JOIN_DATE'];
  const rows = state.data.map(e =>
    [e.emp_id, `"${e.emp_name}"`, e.department, `"${e.designation}"`, e.salary, e.salary_curr, e.join_date].join(',')
  );
  const csv = [headers.join(','), ...rows].join('\n');
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
  const url  = URL.createObjectURL(blob);
  const a    = document.createElement('a');
  a.href = url; a.download = 'ZEMPLOYEE_DATA.csv'; a.click();
  URL.revokeObjectURL(url);
  showToast('⬇ CSV Exported: ZEMPLOYEE_DATA.csv');
}

// ─── TOAST NOTIFICATION ─────────────────────────────────────────
let toastTimer;
function showToast(msg) {
  const toast = document.getElementById('toast');
  toast.textContent = msg;
  toast.classList.remove('hidden');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.add('hidden'), 3000);
}
