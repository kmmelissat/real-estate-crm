import { LightningElement, wire } from 'lwc';
import getUnidades from '@salesforce/apex/UnidadController.getUnidades';

const fmt = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD', maximumFractionDigits: 0 });

export default class UnidadCatalogo extends LightningElement {
    proyectoId = null;
    habitaciones = null;
    precioMax = null;
    allProyectos = new Map();

    @wire(getUnidades, { proyectoId: '$proyectoId', precioMax: '$precioMax', habitaciones: '$habitaciones' })
    wiredUnidades;

    get unidades() {
        const data = this.wiredUnidades?.data || [];
        data.forEach((u) => {
            if (u.Proyecto__c && !this.allProyectos.has(u.Proyecto__c)) {
                this.allProyectos.set(u.Proyecto__c, u.Proyecto__r?.Name);
            }
        });
        return data.map((u) => ({
            id: u.Id,
            nombre: u.Name,
            proyecto: u.Proyecto__r?.Name,
            precio: fmt.format(u.Precio__c ?? 0),
            habitaciones: u.Habitaciones__c,
            banos: u.Banos__c,
            area: u.Area_m2__c,
            imagen: u.Imagen_URL__c,
            disponible: u.Disponible__c,
            badge: u.Disponible__c ? 'badge badge-ok' : 'badge badge-off',
            badgeLabel: u.Disponible__c ? 'Disponible' : 'Vendida',
            url: '/' + u.Id
        }));
    }

    get proyectoOptions() {
        return [{ label: 'Todos los proyectos', value: '' }].concat(
            [...this.allProyectos].map(([value, label]) => ({ label, value }))
        );
    }

    get habitacionesOptions() {
        return [{ label: 'Cualquiera', value: '' }].concat(
            [1, 2, 3, 4].map((n) => ({ label: n + (n === 1 ? ' habitación' : ' habitaciones'), value: String(n) }))
        );
    }

    get total() {
        return this.unidades.length;
    }

    get isEmpty() {
        return this.wiredUnidades?.data && this.unidades.length === 0;
    }

    get hasError() {
        return !!this.wiredUnidades?.error;
    }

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
        this.template.querySelectorAll('lightning-combobox, lightning-input').forEach((el) => {
            el.value = '';
        });
    }
}
