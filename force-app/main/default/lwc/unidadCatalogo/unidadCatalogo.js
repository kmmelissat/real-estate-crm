import { LightningElement, wire } from 'lwc';
import getUnidades from '@salesforce/apex/UnidadController.getUnidades';
import getProyectos from '@salesforce/apex/UnidadController.getProyectos';
import calcular from '@salesforce/apex/MortgageCalculator.calcular';

const MAX_COMPARE = 3;
const usd = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });
const usd2 = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 2 });

export default class UnidadCatalogo extends LightningElement {
    proyectoId = null;
    habitaciones = null;
    precioMax = null;

    selectedIds = [];
    calcUnitId = null;
    prima = 20;
    tasa = 7.5;
    plazo = 20;
    calcResult = null;
    calcError = null;

    @wire(getProyectos)
    wiredProyectos;

    @wire(getUnidades, { proyectoId: '$proyectoId', precioMax: '$precioMax', habitaciones: '$habitaciones' })
    wiredUnidades;

    // ---------- Datos de vista ----------
    get rawUnidades() {
        return this.wiredUnidades?.data || [];
    }

    get unidades() {
        return this.rawUnidades.map((u) => {
            const selected = this.selectedIds.includes(u.Id);
            return {
                id: u.Id,
                nombre: u.Name,
                proyecto: u.Proyecto__r?.Name,
                precio: usd.format(u.Precio__c ?? 0),
                habitaciones: u.Habitaciones__c,
                banos: u.Banos__c,
                area: u.Area_m2__c,
                imagen: u.Imagen_URL__c,
                badge: u.Disponible__c ? 'badge badge-ok' : 'badge badge-off',
                badgeLabel: u.Disponible__c ? 'Disponible' : 'Vendida',
                url: '/' + u.Id,
                selected,
                compareLabel: selected ? 'Quitar' : 'Comparar',
                compareVariant: selected ? 'brand' : 'neutral',
                compareDisabled: !selected && this.selectedIds.length >= MAX_COMPARE
            };
        });
    }

    get proyectoOptions() {
        const list = (this.wiredProyectos?.data || []).map((p) => ({ label: p.Name, value: p.Id }));
        return [{ label: 'Todos los proyectos', value: '' }, ...list];
    }

    get habitacionesOptions() {
        return [
            { label: 'Cualquiera', value: '' },
            ...[1, 2, 3, 4].map((n) => ({ label: `${n} ${n === 1 ? 'habitación' : 'habitaciones'}`, value: String(n) }))
        ];
    }

    get total() {
        return this.rawUnidades.length;
    }

    get isEmpty() {
        return !!this.wiredUnidades?.data && this.rawUnidades.length === 0;
    }

    get hasError() {
        return !!this.wiredUnidades?.error;
    }

    // ---------- Comparación ----------
    get compared() {
        return this.rawUnidades.filter((u) => this.selectedIds.includes(u.Id));
    }

    get showCompare() {
        return this.compared.length >= 2;
    }

    get compareCount() {
        return this.selectedIds.length;
    }

    get compareRows() {
        const cols = this.compared;
        const min = (fn) => Math.min(...cols.map(fn));
        const row = (label, fn, format, best) => ({
            label,
            cells: cols.map((u) => ({
                key: u.Id,
                value: format(fn(u)),
                className: best && fn(u) === best(...cols.map(fn)) ? 'cell best' : 'cell'
            }))
        });
        const perM2 = (u) => (u.Area_m2__c ? Math.round(u.Precio__c / u.Area_m2__c) : 0);
        return [
            row('Proyecto', (u) => u.Proyecto__r?.Name, (v) => v),
            row('Precio', (u) => u.Precio__c ?? 0, (v) => usd.format(v), Math.min),
            row('Habitaciones', (u) => u.Habitaciones__c ?? 0, (v) => v, Math.max),
            row('Baños', (u) => u.Banos__c ?? 0, (v) => v, Math.max),
            row('Área (m²)', (u) => u.Area_m2__c ?? 0, (v) => v, Math.max),
            row('Precio por m²', perM2, (v) => usd.format(v), min)
        ];
    }

    get compareHeaders() {
        return this.compared.map((u) => ({ key: u.Id, nombre: u.Name }));
    }

    // ---------- Calculadora ----------
    get calcUnit() {
        return this.rawUnidades.find((u) => u.Id === this.calcUnitId);
    }

    get showCalc() {
        return !!this.calcUnit;
    }

    get calcTitle() {
        const u = this.calcUnit;
        return u ? `${u.Name} · ${u.Proyecto__r?.Name} · ${usd.format(u.Precio__c ?? 0)}` : '';
    }

    get calcView() {
        const r = this.calcResult;
        if (!r) return null;
        return {
            cuota: usd2.format(r.cuotaMensual),
            financiado: usd2.format(r.montoFinanciado),
            intereses: usd2.format(r.totalIntereses),
            total: usd2.format(r.totalPagado)
        };
    }

    // ---------- Handlers ----------
    handleProyecto(e) {
        this.proyectoId = e.detail.value || null;
    }

    handleHabitaciones(e) {
        this.habitaciones = e.detail.value ? parseInt(e.detail.value, 10) : null;
    }

    handlePrecio(e) {
        const v = e.detail.value;
        this.precioMax = v ? Number(v) : null;
    }

    handleReset() {
        this.proyectoId = null;
        this.habitaciones = null;
        this.precioMax = null;
        this.template.querySelectorAll('lightning-combobox, lightning-input[data-filter]').forEach((el) => {
            el.value = '';
        });
    }

    handleToggleCompare(e) {
        const id = e.currentTarget.dataset.id;
        this.selectedIds = this.selectedIds.includes(id)
            ? this.selectedIds.filter((x) => x !== id)
            : [...this.selectedIds, id].slice(0, MAX_COMPARE);
    }

    handleClearCompare() {
        this.selectedIds = [];
    }

    handleOpenCalc(e) {
        this.calcUnitId = e.currentTarget.dataset.id;
        this.calcResult = null;
        this.calcError = null;
        this.runCalc();
    }

    handleCloseCalc() {
        this.calcUnitId = null;
    }

    handleCalcInput(e) {
        const { field } = e.currentTarget.dataset;
        const raw = e.detail.value;
        this[field] = raw === '' ? null : Number(raw);
        this.runCalc();
    }

    async runCalc() {
        const unit = this.calcUnit;
        if (!unit) return;
        try {
            this.calcResult = await calcular({
                precio: unit.Precio__c,
                primaPct: this.prima,
                tasaAnual: this.tasa,
                plazoAnios: this.plazo
            });
            this.calcError = null;
        } catch (err) {
            this.calcResult = null;
            this.calcError = err?.body?.message || 'No se pudo calcular la cuota.';
        }
    }
}
