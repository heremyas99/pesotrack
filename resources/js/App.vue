<script setup>
import { computed, ref } from 'vue'
import DailySummary from './components/DailySummary.vue'
import { formatPesos } from './money'

const storageKey = 'pesotrack.entries.v1'
const types = ['Allowance', 'Expense']

function localDate() {
    const today = new Date()
    const month = String(today.getMonth() + 1).padStart(2, '0')
    const day = String(today.getDate()).padStart(2, '0')
    return `${today.getFullYear()}-${month}-${day}`
}

const selectedDate = ref(localDate())
const description = ref('')
const type = ref('Allowance')
const amount = ref('')
const validationMessage = ref('')
const storageMessage = ref('')
const entries = ref([])

try {
    const savedEntries = JSON.parse(localStorage.getItem(storageKey) ?? '[]')
    if (!Array.isArray(savedEntries)) {
        throw new Error('Invalid entry list')
    }
    entries.value = savedEntries
} catch {
    storageMessage.value = 'Saved entries could not be read from this browser.'
}

const dailyEntries = computed(() =>
    entries.value.filter((entry) => entry.date === selectedDate.value),
)
const totalAllowance = computed(() =>
    dailyEntries.value.reduce((total, entry) =>
        total + (entry.type === 'Allowance' ? entry.centavos : 0), 0),
)
const totalExpenses = computed(() =>
    dailyEntries.value.reduce((total, entry) =>
        total + (entry.type === 'Expense' ? entry.centavos : 0), 0),
)
const balance = computed(() => totalAllowance.value - totalExpenses.value)

function saveEntries(nextEntries) {
    try {
        localStorage.setItem(storageKey, JSON.stringify(nextEntries))
        entries.value = nextEntries
        storageMessage.value = ''
        return true
    } catch {
        storageMessage.value = 'Changes could not be saved. Check that browser storage is available.'
        return false
    }
}

function addEntry() {
    validationMessage.value = ''
    const name = description.value.trim()
    const rawAmount = amount.value.trim()

    if (!selectedDate.value) {
        validationMessage.value = 'Choose a date for this entry.'
        return
    }
    if (!name) {
        validationMessage.value = 'Enter a description.'
        return
    }
    if (!types.includes(type.value)) {
        validationMessage.value = 'Choose Allowance or Expense.'
        return
    }
    if (!/^(?:\d+(?:\.\d{1,2})?|\.\d{1,2})$/.test(rawAmount)) {
        validationMessage.value = 'Enter a positive amount with up to two decimal places.'
        return
    }

    const [pesos, fraction = ''] = rawAmount.split('.')
    const centavos = Number(pesos + fraction.padEnd(2, '0'))
    if (centavos <= 0) {
        validationMessage.value = 'Enter an amount greater than zero.'
        return
    }
    const currentTotal = type.value === 'Allowance' ? totalAllowance.value : totalExpenses.value
    if (!Number.isSafeInteger(currentTotal + centavos)) {
        validationMessage.value = 'This amount is too large to save for the selected date.'
        return
    }

    const entry = {
        id: crypto.getRandomValues(new Uint32Array(4)).join('-'),
        date: selectedDate.value,
        description: name,
        type: type.value,
        centavos,
    }

    if (saveEntries([...entries.value, entry])) {
        description.value = ''
        amount.value = ''
    }
}

function deleteEntry(id) {
    saveEntries(entries.value.filter((entry) => entry.id !== id))
}
</script>

<template>
    <main class="tracker">
        <header class="tracker-header">
            <div>
                <h1>PesoTrack</h1>
                <p>Personal daily allowance &amp; expense tracker</p>
            </div>
            <label class="date-picker">
                Date
                <input v-model="selectedDate" type="date" required />
            </label>
        </header>

        <DailySummary :allowance="totalAllowance" :expenses="totalExpenses" :balance="balance" />
        <p v-show="storageMessage" class="error" role="alert">{{ storageMessage }}</p>

        <div class="ledger">
            <section aria-labelledby="entry-heading">
                <h2 id="entry-heading">New entry</h2>
                <form novalidate @submit.prevent="addEntry">
                    <label>
                        Description
                        <input v-model="description" type="text" placeholder="e.g. Lunch" required />
                    </label>
                    <div class="form-field">
                        <label for="entry-type">Type</label>
                        <select id="entry-type" v-model="type">
                            <option>Allowance</option>
                            <option>Expense</option>
                        </select>
                    </div>
                    <label>
                        Amount (₱)
                        <input v-model="amount" type="text" inputmode="decimal" placeholder="0.00" required />
                    </label>
                    <p v-show="validationMessage" class="error" role="alert">{{ validationMessage }}</p>
                    <button class="save-button" type="submit">Save entry</button>
                </form>
            </section>

            <section class="entries" aria-labelledby="entries-heading">
                <h2 id="entries-heading">Daily entries</h2>
                <p v-if="dailyEntries.length === 0" class="empty-state">No entries for this date.</p>
                <ul v-else class="entry-list">
                    <li
                        v-for="entry in dailyEntries"
                        :key="entry.id"
                        :class="['entry', entry.type === 'Allowance' ? 'entry--allowance' : 'entry--expense']"
                    >
                        <div class="entry-details">
                            <strong>{{ entry.description }}</strong>
                            <span>{{ entry.type }}</span>
                        </div>
                        <strong class="entry-amount">{{ formatPesos(entry.centavos) }}</strong>
                        <button class="delete-button" type="button" @click="deleteEntry(entry.id)">
                            Delete
                        </button>
                    </li>
                </ul>
            </section>
        </div>
    </main>
</template>
