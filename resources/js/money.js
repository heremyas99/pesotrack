const wholePesos = new Intl.NumberFormat('en-PH')

export function formatPesos(centavos) {
    const absolute = Math.abs(centavos)
    const fraction = absolute % 100
    const pesos = (absolute - fraction) / 100
    const sign = centavos < 0 ? '-' : ''
    return `${sign}₱${wholePesos.format(pesos)}.${String(fraction).padStart(2, '0')}`
}
