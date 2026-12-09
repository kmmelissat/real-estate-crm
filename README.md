# CRM Inmobiliario

CRM inmobiliario construido en Salesforce (Apex, LWC y Flow) para gestionar proyectos, unidades, clientes potenciales y visitas en El Salvador, Guatemala y Panamá.

Permite a un equipo de ventas explorar el inventario con filtros, comparar unidades, calcular la cuota de una hipoteca y capturar leads que se asignan solos y reciben seguimiento automático.

## Capturas

> Reemplaza estos placeholders con tus capturas o con el GIF de la demo (carpeta `docs/`).

| Catálogo de unidades | Comparación y calculadora |
|---|---|
| ![Catálogo](docs/catalogo.png) | ![Comparación](docs/comparacion.png) |

| Dashboard | Lead Hot con tarea automática |
|---|---|
| ![Dashboard](docs/dashboard.png) | ![Flow](docs/flow.png) |

![Demo](docs/demo.gif)

## Features

- **Catálogo de unidades (LWC `unidadCatalogo`)**: tarjetas con foto, precio, habitaciones, baños y área. Filtros por proyecto, habitaciones y precio máximo.
- **Comparación**: selecciona hasta 3 unidades y míralas en una tabla que resalta el mejor valor de cada fila (precio, área, precio por m²).
- **Calculadora de cuota**: prima, tasa y plazo editables, con el cálculo en Apex (`MortgageCalculator`) y mensajes de error de validación.
- **Asignación automática de leads**: un trigger asigna cada lead nuevo al agente con menos leads abiertos (`LeadAssignmentService`).
- **Flow de seguimiento (`Lead_Nuevo_Seguimiento`)** al crear un lead:
  - crea una tarea de seguimiento a 24 h para el owner,
  - marca el lead como `Hot` si el presupuesto supera 150 000,
  - envía un correo de bienvenida si el lead tiene email.
- **Reportes y dashboard**: leads por estado, leads por proyecto y unidades disponibles por proyecto.
- **App Lightning "CRM Inmobiliario"** con todas las pestañas y un permission set (`CRM_Inmobiliario`).

## Modelo de datos

```mermaid
erDiagram
    Proyecto__c ||--o{ Unidad__c : "tiene"
    Unidad__c ||--o{ Visita__c : "recibe"
    Lead ||--o{ Visita__c : "agenda"
    Unidad__c ||--o{ Lead : "Unidad_Interes__c"

    Proyecto__c {
        text Name
        text Ciudad__c
        picklist Pais__c "SV, GT, PA"
        text Desarrolladora__c
        picklist Estado__c "Preventa, Construcción, Entregado"
        url Imagen_URL__c
    }
    Unidad__c {
        text Name
        lookup Proyecto__c
        currency Precio__c
        number Habitaciones__c
        number Banos__c
        number Area_m2__c
        checkbox Disponible__c
        url Imagen_URL__c
    }
    Visita__c {
        lookup Lead__c
        lookup Unidad__c
        date Fecha__c
        picklist Estado__c "Agendada, Realizada, Cancelada"
    }
    Lead {
        currency Presupuesto__c
        lookup Unidad_Interes__c
        formula Proyecto_Interes__c "desde la unidad"
    }
```

## Cómo desplegar

### Requisitos
- Una org de Salesforce con permiso para crear objetos personalizados. Las orgs trial de tipo *Base Edition* no lo permiten: usa una [Developer Edition gratuita](https://developer.salesforce.com/signup).
- [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) (`npm install -g @salesforce/cli`).

### Pasos

1. **Conecta tu org**
   ```bash
   sf org login web --set-default --alias crm
   ```
2. **Despliega todo el proyecto con sus tests**
   ```bash
   sf project deploy start --target-org crm --test-level RunLocalTests
   ```
   Si algo falla y quieres aislar el error, despliega por partes y en este orden:
   `objects` → `classes` → `email` → `workflows` → `flows` → `reportTypes` → `reports` → `dashboards` → `triggers` → `layouts` → `tabs` → `lwc` → `cspTrustedSites` → `permissionsets` → `applications`.
3. **Asigna el permission set a tu usuario** (sin esto no verás los campos personalizados):
   ```bash
   sf org assign permset --name CRM_Inmobiliario --target-org crm
   ```
4. **Desactiva el flow antes de cargar datos** para no generar tareas ni correos falsos. En Setup → Flows, abre `Lead_Nuevo_Seguimiento` y pulsa *Deactivate*.
5. **Carga los datos de prueba** (3 proyectos, 18 unidades, 10 leads y 8 visitas):
   ```bash
   sf apex run --file scripts/data.apex --target-org crm
   ```
6. **Reactiva el flow** (Setup → Flows → *Activate*).
7. **Abre la app**: en el iniciador de aplicaciones (los nueve puntos) busca **CRM Inmobiliario**.

### Probar el flow
Crea un lead con **Presupuesto = 200000** y un email tuyo. Debe quedar con Rating `Hot`, tener una tarea asignada a su owner y llegarte el correo de bienvenida.

### Tests
```bash
sf apex run test --target-org crm --test-level RunLocalTests --code-coverage --result-format human --wait 10
```
15 tests; cobertura del 100 % en `UnidadController`, `MortgageCalculator`, `LeadAssignmentService` y `LeadTrigger`.

## Decisiones técnicas

- **Trigger delgado + clase de servicio**: `LeadTrigger` solo delega en `LeadAssignmentService`, que se prueba de forma aislada (con un `poolOverride` visible solo en tests).
- **Reparto por carga, no round-robin**: asignar al agente con menos leads abiertos compensa cuando alguien ya trae carga acumulada. El servicio es bulk-safe (2 consultas y 1 DML para cualquier número de leads).
- **Flow para lo declarativo, Apex para lo que requiere lógica**: tarea, rating y correo viven en un Flow (fácil de editar por un admin); la asignación por carga necesita agregados y vive en Apex.
- **Seguridad**: las clases usan `with sharing` y las consultas `WITH USER_MODE` o `AccessLevel.USER_MODE`, así que respetan permisos de campo y objeto. El acceso a las clases se concede desde el permission set.
- **SOQL dinámico con binds**: `getUnidades` arma filtros opcionales con `Database.queryWithBinds`, sin concatenar valores del usuario.
- **Consultas acotadas**: todas llevan `LIMIT` (200 unidades y proyectos, 500 usuarios del pool).
- **Cálculo financiero en el servidor**: la cuota se calcula en Apex con la fórmula de amortización fija y valida rangos (tasa 0–100 %, plazo 1–50 años, prima 0–99.99 %).
- **Proyecto de interés como fórmula**: el lead solo guarda la unidad de interés; el proyecto se deriva, así no puede quedar inconsistente.
- **Reportes con gráfico propio**: el dashboard reutiliza los gráficos definidos en cada reporte (`useReportChart`) en vez de redefinirlos.

## Limitaciones conocidas

- Los reportes de leads usan el scope `user` (el tipo `LeadList` no admite `organization`), así que cada persona ve sus propios leads.
- Las imágenes de los datos de prueba vienen de `picsum.photos` (fotos aleatorias, no inmuebles reales). El sitio está autorizado en `cspTrustedSites`.
- No hay tests Jest para el componente LWC.

## Estructura

```
force-app/main/default/
├── applications/   App Lightning "CRM Inmobiliario"
├── classes/        UnidadController, MortgageCalculator, LeadAssignmentService + tests
├── dashboards/     Dashboard del CRM
├── flows/          Lead_Nuevo_Seguimiento
├── lwc/            unidadCatalogo
├── objects/        Proyecto__c, Unidad__c, Visita__c y campos de Lead
├── reports/        3 reportes + tipo de reporte personalizado
└── triggers/       LeadTrigger
scripts/data.apex   Datos de prueba
```
