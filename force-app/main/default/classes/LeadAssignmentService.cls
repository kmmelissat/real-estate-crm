public with sharing class LeadAssignmentService {

    private static final String PERMISSION_SET = 'CRM_Inmobiliario';

    // Solo para tests: limita el pool a estos usuarios.
    @TestVisible private static Set<Id> poolOverride;

    // Asigna cada lead al usuario del pool con menos leads abiertos.
    public static void assign(List<Lead> newLeads) {
        if (newLeads == null || newLeads.isEmpty()) {
            return;
        }

        Set<Id> newLeadIds = new Map<Id, Lead>(newLeads).keySet();

        // Pool: usuarios activos con el permission set del CRM
        List<Id> poolIds = new List<Id>();
        for (User u : [
            SELECT Id FROM User
            WHERE IsActive = true
            AND Id IN (SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSet.Name = :PERMISSION_SET)
            ORDER BY Id
            LIMIT 500
        ]) {
            if (poolOverride == null || poolOverride.contains(u.Id)) {
                poolIds.add(u.Id);
            }
        }
        if (poolIds.isEmpty()) {
            return;
        }

        // Carga actual (sin contar los leads que se están insertando)
        Map<Id, Integer> load = new Map<Id, Integer>();
        for (Id userId : poolIds) {
            load.put(userId, 0);
        }
        for (AggregateResult ar : [
            SELECT OwnerId ownerId, COUNT(Id) total
            FROM Lead
            WHERE IsConverted = false AND OwnerId IN :poolIds AND Id NOT IN :newLeadIds
            GROUP BY OwnerId
        ]) {
            load.put((Id) ar.get('ownerId'), (Integer) ar.get('total'));
        }

        List<Lead> toUpdate = new List<Lead>();
        for (Lead l : newLeads) {
            Id target = leastLoaded(poolIds, load);
            load.put(target, load.get(target) + 1);
            toUpdate.add(new Lead(Id = l.Id, OwnerId = target));
        }
        update toUpdate;
    }

    private static Id leastLoaded(List<Id> poolIds, Map<Id, Integer> load) {
        Id best = poolIds[0];
        for (Id userId : poolIds) {
            if (load.get(userId) < load.get(best)) {
                best = userId;
            }
        }
        return best;
    }
}
