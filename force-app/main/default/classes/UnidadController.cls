public with sharing class UnidadController {

    private static final String FIELDS =
        'Id, Name, Proyecto__c, Proyecto__r.Name, Precio__c, Habitaciones__c, Banos__c, Area_m2__c, Disponible__c, Imagen_URL__c';

    // Todos los filtros son opcionales (null = sin filtro).
    @AuraEnabled(cacheable=true)
    public static List<Unidad__c> getUnidades(Id proyectoId, Decimal precioMax, Integer habitaciones) {
        List<String> conditions = new List<String>();
        Map<String, Object> binds = new Map<String, Object>();

        if (proyectoId != null) {
            conditions.add('Proyecto__c = :proyectoId');
            binds.put('proyectoId', proyectoId);
        }
        if (precioMax != null) {
            conditions.add('Precio__c <= :precioMax');
            binds.put('precioMax', precioMax);
        }
        if (habitaciones != null) {
            conditions.add('Habitaciones__c = :habitaciones');
            binds.put('habitaciones', habitaciones);
        }

        String query = 'SELECT ' + FIELDS + ' FROM Unidad__c';
        if (!conditions.isEmpty()) {
            query += ' WHERE ' + String.join(conditions, ' AND ');
        }
        query += ' ORDER BY Precio__c ASC LIMIT 200';
        return (List<Unidad__c>) Database.queryWithBinds(query, binds, AccessLevel.USER_MODE);
    }

    // Proyectos para el filtro del catálogo (independiente de los filtros activos).
    @AuraEnabled(cacheable=true)
    public static List<Proyecto__c> getProyectos() {
        return [SELECT Id, Name FROM Proyecto__c WITH USER_MODE ORDER BY Name LIMIT 200];
    }

    @AuraEnabled(cacheable=true)
    public static List<Unidad__c> getUnidadesByIds(List<Id> ids) {
        if (ids == null || ids.isEmpty()) {
            return new List<Unidad__c>();
        }
        return [
            SELECT Id, Name, Proyecto__c, Proyecto__r.Name, Precio__c, Habitaciones__c, Banos__c,
                   Area_m2__c, Disponible__c, Imagen_URL__c
            FROM Unidad__c
            WHERE Id IN :ids
            WITH USER_MODE
            ORDER BY Precio__c ASC
            LIMIT 200
        ];
    }
}
