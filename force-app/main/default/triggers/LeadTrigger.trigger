trigger LeadTrigger on Lead (after insert) {
    LeadAssignmentService.assign(Trigger.new);
}
