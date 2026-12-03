<script setup>
import { formatPesos } from '../money'

defineProps({
    allowance: { type: Number, required: true },
    expenses: { type: Number, required: true },
    balance: { type: Number, required: true },
})
</script>

<template>
    <dl class="summary" aria-label="Daily totals" aria-live="polite">
        <div class="summary-balance">
            <dt>Remaining balance</dt>
            <dd>{{ formatPesos(balance) }}</dd>
        </div>
        <div class="summary-amount summary-allowance">
            <dt>Total allowance</dt>
            <dd>{{ formatPesos(allowance) }}</dd>
        </div>
        <div class="summary-amount summary-expenses">
            <dt>Total expenses</dt>
            <dd>{{ formatPesos(expenses) }}</dd>
        </div>
    </dl>
</template>
