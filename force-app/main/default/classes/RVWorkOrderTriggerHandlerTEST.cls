@IsTest
private class RVWorkOrderTriggerHandlerTEST {
  @TestSetup
  static void createTestData() {
    Id personAccountRecordTypeId = [
      SELECT Id
      FROM RecordType
      WHERE SObjectType = 'Account' AND IsPersonType = TRUE
      LIMIT 1
    ]
    .Id;
    Account owner = new Account(
      RecordTypeId = personAccountRecordTypeId,
      FirstName = 'Test',
      LastName = 'Owner'
    );
    insert owner;

    insert new rv_Rig__c(Owner__c = owner.Id);
  }

  @IsTest
  static void createsTaskForRepairWorkOrdersOnly() {
    Id rigId = [SELECT Id FROM rv_Rig__c LIMIT 1].Id;
    Id repairRecordTypeId = Schema.SObjectType.rv_Work_Order__c.getRecordTypeInfosByDeveloperName()
      .get('Repair')
      .getRecordTypeId();
    Id maintenanceRecordTypeId = Schema.SObjectType.rv_Work_Order__c.getRecordTypeInfosByDeveloperName()
      .get('Maintenance')
      .getRecordTypeId();
    String issueWorkRequested = '<p>Replace the water pump.</p>';
    List<rv_Work_Order__c> workOrders = new List<rv_Work_Order__c>{
      new rv_Work_Order__c(
        RecordTypeId = repairRecordTypeId,
        Rig__c = rigId,
        Status__c = 'Inquiry',
        Issue_Work_Requested__c = issueWorkRequested
      ),
      new rv_Work_Order__c(
        RecordTypeId = maintenanceRecordTypeId,
        Rig__c = rigId,
        Status__c = 'Inquiry',
        Issue_Work_Requested__c = '<p>Change the oil.</p>'
      )
    };

    Test.startTest();
    insert workOrders;
    Test.stopTest();

    List<rv_Work_Order_Task__c> workOrderTasks = [
      SELECT Work_Order__c, Description__c, Type__c
      FROM rv_Work_Order_Task__c
      WHERE Work_Order__c IN :workOrders
    ];

    System.assertEquals(
      1,
      workOrderTasks.size(),
      'Only repair work orders should create tasks.'
    );
    System.assertEquals(
      workOrders[0].Id,
      workOrderTasks[0].Work_Order__c,
      'The task should be related to the repair work order.'
    );
    System.assertEquals(
      issueWorkRequested,
      workOrderTasks[0].Description__c,
      'The task description should match the requested work.'
    );
    System.assertEquals(
      'Diagnostic',
      workOrderTasks[0].Type__c,
      'The task type should default to Diagnostic.'
    );
  }
}
