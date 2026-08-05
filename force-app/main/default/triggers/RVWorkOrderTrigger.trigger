trigger RVWorkOrderTrigger on rv_Work_Order__c(after insert) {
  RVWorkOrderTriggerHandler.afterInsert(Trigger.new);
}
