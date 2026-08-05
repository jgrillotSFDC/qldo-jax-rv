public without sharing class RVWorkOrderTriggerHandler {
  public static void afterInsert(List<rv_Work_Order__c> workOrders) {
    Id repairRecordTypeId = Schema.SObjectType.rv_Work_Order__c.getRecordTypeInfosByDeveloperName()
      .get('Repair')
      .getRecordTypeId();
    List<rv_Work_Order_Task__c> workOrderTasks = new List<rv_Work_Order_Task__c>();

    for (rv_Work_Order__c workOrder : workOrders) {
      if (workOrder.RecordTypeId == repairRecordTypeId) {
        workOrderTasks.add(
          new rv_Work_Order_Task__c(
            Work_Order__c = workOrder.Id,
            Description__c = workOrder.Issue_Work_Requested__c,
            Type__c = 'Diagnostic'
          )
        );
      }
    }

    if (!workOrderTasks.isEmpty()) {
      Database.insert(workOrderTasks, AccessLevel.USER_MODE);
    }
  }
}
