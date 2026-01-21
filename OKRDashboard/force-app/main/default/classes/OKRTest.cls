@isTest
private class OKRTest {
    @TestSetup
    static void makeData(){
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User testUser = new User(
        FirstName = 'Test',
        LastName = 'User',
        Email = 'test.user123@example.com',
        Username = 'testuser' + Math.random() + '@example.com',
        Alias = 'tuser',
        TimeZoneSidKey = 'Europe/Bucharest',
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US',
        ProfileId = p.Id
        );
        insert testUser;
    }


    @isTest
    static void getUserObjectivesTest() {
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];


        List<Objective__c> objectives = new List<Objective__c>();
        for(Integer i = 0; i < 3; i++){
            Objective__c objective = new Objective__c(
                Name = 'Test Objective ' + i,
                Simple_Name__c = 'TestName',
                Description__c = 'Test Objective ' + i,
                Assigned_to__c = testUser.Id,
                Objective_Year__c = 2025 - i
            );
            objectives.add(objective);
        }

        insert objectives;

        Key_Result__c kr = new Key_Result__c(
            Objective__c = objectives[0].Id,
            Simple_Name__c = 'TestName'
        );

        insert kr;

        Test.startTest();
            List<OKRController.ObjectiveWrapper> obj = OKRController.getUserObjectives(testUser.Id, 2025);
        Test.stopTest();
        System.assertEquals(1, obj.size(), 'There should be 1 objective');
        System.assertEquals(1, obj[0].keyResults.size(), 'First objective should have 1 key result');
    }
    @isTest
    static void createObjectiveTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];

        Test.startTest();
            Id newObjectiveId = OKRController.createObjective('Test Objective', 'Test Objective Description', testUser.Id, 2025);
        Test.stopTest();
        Objective__c obj = [SELECT Id FROM Objective__c WHERE Id = :newObjectiveId LIMIT 1];

        System.assertEquals(newObjectiveId, obj.Id, 'The objective should have been created');
    }
    @isTest
    static void createKeyResultTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];

        Objective__c objective = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Description__c = 'Test Objective Description',
            Assigned_to__c = testUser.Id,
            Objective_Year__c = 2025
        );

        insert objective;

        Test.startTest();
            Id newKeyResultId = OKRController.createKeyResult(objective.Id, 'TestName');
        Test.stopTest();
        Key_Result__c kr = [SELECT Id FROM Key_Result__c WHERE Id = :newKeyResultId LIMIT 1];

        System.assertEquals(newKeyResultId, kr.Id, 'The key result should have been created');
    }


    @isTest
    static void createSurveyTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];
        
        Objective__c objective = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Description__c = 'Test Objective Description',
            Assigned_to__c = testUser.Id,
            Objective_Year__c = 2025
        );

        insert objective;
        
        Id newKR = OKRController.createKeyResult(objective.Id, 'TestName');
        Id target = OKRController.createTarget(newKR, 5, 'Surveys', 'Completed');

        Date testDate = Date.newInstance(2025, 12, 12);
    
        Test.startTest();
            Id newSurveyId = OKRController.createSurvey(target, 'testName', 'testem@example.com', 'Sent', testDate, 'testDesc');
            Id newSurveyId2 = OKRController.createSurvey(target, 'testName2', 'testem@example.com', 'Completed', testDate, 'testDesc');
        Test.stopTest();

        List<Survey__c> surveys = [SELECT Id, Name, Status__c FROM Survey__c WHERE Target__c = :target];
        System.assertEquals(2, surveys.size(), 'There should be 2 surveys');
        System.assertEquals('testName', surveys[0].Name, 'The survey should be named testName');
        System.assertEquals('Sent', surveys[0].Status__c, 'The survey should be in the Sent status');
        Target__c t = [SELECT Id, Current_Value__c FROM Target__c where Id = :target LIMIT 1];
        System.assertEquals(1, t.Current_Value__c, 'The current value should be 1');
    }

    @isTest
    static void createReviewTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];
        
        Objective__c objective = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Description__c = 'Test Objective Description',
            Assigned_to__c = testUser.Id,
            Objective_Year__c = 2025
        );

        insert objective;

        Id newKR = OKRController.createKeyResult(objective.Id, 'TestName');
        Id target = OKRController.createTarget(newKR, 5, 'Reviews', 'Approved');
    
        Date testDate = Date.newInstance(2025, 12, 12);

        Test.startTest();
            Id newReviewId = OKRController.createReview(target, 'testName', testDate, 'Submitted', 'TestDesc', 'testemail@example.com');
            Id newReviewId2 = OKRController.createReview(target, 'testName', testDate, 'Approved', 'TestDesc', 'testemail@example.com');
        Test.stopTest();

        List<Review__c> reviews = [SELECT Id, Name, Status__c FROM Review__c WHERE Target__c = :target];
        System.assertEquals(2, reviews.size(), 'There should be 2 review');
        System.assertEquals('testName', reviews[0].Name, 'The review should be named testName');
        System.assertEquals('Submitted', reviews[0].Status__c, 'The review should be in the Submitted status');
        Target__c t = [SELECT Id, Current_Value__c FROM Target__c where Id = :target LIMIT 1];
        System.assertEquals(1, t.Current_Value__c, 'The current value should be 1');
    }

    @isTest
    static void createGoogleRevTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];
        
        Objective__c objective = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Description__c = 'Test Objective Description',
            Assigned_to__c = testUser.Id,
            Objective_Year__c = 2025
        );

        insert objective;

        Id newKR = OKRController.createKeyResult(objective.Id, 'TestName');
        Id target = OKRController.createTarget(newKR, 5, 'Google Reviews', '');

        Date testDate = Date.newInstance(2025, 12, 12);

        Test.startTest();
            Id newGoogleRevId = OKRController.createGoogleRev(target, 'testName', 'Test Comment', testDate, 'Rolland', '4', 'testemail@example.com');
        Test.stopTest();

        List<Google_Review__c> googleRevs = [SELECT Id, Name, Comment__c, Rating__c FROM Google_Review__c WHERE Target__c = :target];
        System.assertEquals(1, googleRevs.size(), 'There should be 1 google review');
        System.assertEquals('testName', googleRevs[0].Name, 'The google review should be named testName');
        System.assertEquals('Test Comment', googleRevs[0].Comment__c, 'The google review should have the comment');
        System.assertEquals('4', googleRevs[0].Rating__c, 'The google review should have the rating');
        Target__c t = [SELECT Id, Current_Value__c FROM Target__c where Id = :target LIMIT 1];
        System.assertEquals(1, t.Current_Value__c, 'The current value should be 1');
    
    }
    @isTest
    static void createCaseStudyTest(){
        User testUser = [SELECT Id, Name FROM User WHERE Alias = 'tuser' LIMIT 1];
        
        Objective__c objective = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Description__c = 'Test Objective Description',
            Assigned_to__c = testUser.Id,
            Objective_Year__c = 2025
        );

        insert objective;

        Id newKR = OKRController.createKeyResult(objective.Id, 'TestName');
        Id target = OKRController.createTarget(newKR, 5, 'Case Studies', 'Approved');

        Date testDate = Date.newInstance(2025, 12, 12);
        
        Test.startTest();
            Id newCaseStudyId = OKRController.createCaseStudy(target, 'testName', testDate, 'In Review', 'Partner', 'test Desc');
            Id newCaseStudyId2 = OKRController.createCaseStudy(target, 'testName', testDate, 'Approved', 'Partner', 'test Desc');
        Test.stopTest();
            
        List<Case_Study__c> caseStudies = [SELECT Id, Name, Status__c, Type__c FROM Case_Study__c WHERE Target__c = :target];
        System.assertEquals(2, caseStudies.size(), 'There should be 2 case study');
        System.assertEquals('testName', caseStudies[0].Name, 'The case study should be named testName');
        System.assertEquals('In Review', caseStudies[0].Status__c, 'The case study should be in the In Review status');
        System.assertEquals('Partner', caseStudies[0].Type__c, 'The case study should be a Partner case study');
        Target__c t = [SELECT Id, Current_Value__c FROM Target__c where Id = :target LIMIT 1];
        System.assertEquals(1, t.Current_Value__c, 'The current value should be 1');
    }

    @isTest
    static void getSurveyStatusTypesTest(){
        List<String> statusTypes = new List<String>();

        for(Schema.PicklistEntry entry : Survey__c.Status__c.getDescribe().getPicklistValues()){
            statusTypes.add(entry.getValue());
        }

        Test.startTest();
            List<String> getSurveyStatusTypes = OKRController.getSurveyStatusTypes();
        Test.stopTest();

        System.assertEquals(statusTypes.size(), getSurveyStatusTypes.size(), 'The number of status types should be the same');
        for(Integer i = 0; i < statusTypes.size(); i++){
            System.assertEquals(statusTypes[i], getSurveyStatusTypes[i], 'The status type should be the same');
        }
    }

    @isTest
    static void getReviewStatusTypesTest(){
        List<String> statusTypes = new List<String>();

        for(Schema.PicklistEntry entry : Review__c.Status__c.getDescribe().getPicklistValues()){
            statusTypes.add(entry.getValue());
        }

        Test.startTest();
            List<String> getReviewStatusTypes = OKRController.getReviewStatusTypes();
        Test.stopTest();

        System.assertEquals(statusTypes.size(), getReviewStatusTypes.size(), 'The number of status types should be the same');
        for(Integer i = 0; i < statusTypes.size(); i++){
            System.assertEquals(statusTypes[i], getReviewStatusTypes[i], 'The status type should be the same');
        }
    }

    @isTest
    static void getCSStatusTypesTest(){
        List<String> statusTypes = new List<String>();
        statusTypes.clear();
        for (Schema.PicklistEntry entry : Case_Study__c.Status__c.getDescribe().getPicklistValues()) {
            statusTypes.add(entry.getValue());
        }


        Test.startTest();
            List<String> getCSSTypes = OKRController.getCSStatusTypes();
        Test.stopTest();

        System.assertEquals(statusTypes.size(), getCSSTypes.size(), 'The number of status types should be the same');
        for(Integer i = 0; i < statusTypes.size(); i++){
            System.assertEquals(statusTypes[i], getCSSTypes[i], 'The status type should be the same');
        }
    }

    @isTest
    static void getCSTypesTest(){
        List<String> types = new List<String>();

        for(Schema.PicklistEntry entry : Case_Study__c.Type__c.getDescribe().getPicklistValues()){
            types.add(entry.getValue());
        }

        Test.startTest();
            List<String> getCSTypes = OKRController.getCSTypes();
        Test.stopTest();

        System.assertEquals(types.size(), getCSTypes.size(), 'The number of types should be the same');
        for(Integer i = 0; i < types.size(); i++){
            System.assertEquals(types[i], getCSTypes[i], 'The type should be the same');
        }
    }

    @isTest
    static void getUsersTest(){
        List<User> users = [SELECT Id, Name FROM User WHERE IsActive = true ORDER BY Name];

        Test.startTest();
            List<User> getUsers = OKRController.getUsers();
        Test.stopTest();

        System.assertEquals(users.size(), getUsers.size(), 'The number of users should be the same');
    }

    @isTest
    static void getGoogleRevRatingsTest(){
        List<String> ratings = new List<String>();

        for(Schema.PicklistEntry entry : Google_Review__c.Rating__c.getDescribe().getPicklistValues()){
            ratings.add(entry.getValue());

        }

        Test.startTest();
            List<String> getGoogleRevRatings = OKRController.getGoogleRevRatings();
        Test.stopTest();

        System.assertEquals(ratings.size(), getGoogleRevRatings.size(), 'The number of ratings should be the same');
        for(Integer i = 0;i < ratings.size();i++){
            System.assertEquals(ratings[i], getGoogleRevRatings[i], 'The rating should be the same');
        }
    }
    @isTest
    static void getTargetsRelatedToTypeTest(){
        User testUser = [SELECT Id FROM User WHERE Alias = 'tuser' LIMIT 1]; 
        
        Objective__c obj = new Objective__c(
            Name = 'Test Objective',
            Simple_Name__c = 'TestName',
            Assigned_To__c = testUser.Id,
            Objective_Year__c = 2023
        );
        insert obj;

        Key_Result__c testKR = new Key_Result__c(
            Name = 'Test KR',
            Simple_Name__c = 'TestName',
            Objective__c = obj.Id
        );
        insert testKR;
        
        Target__c testTarget = new Target__c(
            Key_Result__c = testKR.Id,
            Type__c = 'Surveys',
            Status_to_Measure__c = 'Sent',
            Needed_Value__c = 10,
            Current_Value__c = 0
        );
        insert testTarget;

        Test.startTest();
            List<OKRController.TargetWrapper> targetWraps = OKRController.getTargetsRelatedToType('Surveys', testUser.Id, 2023);
        Test.stopTest();

        System.assertEquals(1, targetWraps.size(), 'There should be 1 target');
        System.assertEquals(testTarget.Id, targetWraps[0].id, 'The target should be the same');
    }


    @isTest
    static void createTargetTest(){
        User testUser = [SELECT Id FROM User WHERE Alias = 'tuser' LIMIT 1];
        Objective__c obj = new Objective__c(Name='Obj', Simple_Name__c='Obj', Assigned_to__c=testUser.Id, Objective_Year__c=2025);
        insert obj;
        Key_Result__c kr = new Key_Result__c(Objective__c=obj.Id, Simple_Name__c='KR');
        insert kr;
        
        Test.startTest();
        Id tId = OKRController.createTarget(kr.Id, 100, 'Calls', 'Completed');
        Test.stopTest();
        
        Target__c t = [SELECT Id, Type__c FROM Target__c WHERE Id=:tId];
        System.assertEquals('Calls', t.Type__c);
    }

    @isTest
    static void getKRsTest(){
        User testUser = [SELECT Id FROM User WHERE Alias = 'tuser' LIMIT 1];
        Objective__c obj = new Objective__c(Name='Obj', Simple_Name__c='Obj', Assigned_to__c=testUser.Id, Objective_Year__c=2025);
        insert obj;
        Key_Result__c kr = new Key_Result__c(Objective__c=obj.Id, Simple_Name__c='KR');
        insert kr;
        
        Test.startTest();
        List<OKRController.KeyResultWrapper> krs = OKRController.getKRs(obj.Id);
        Test.stopTest();
        
        System.assertEquals(1, krs.size());
        System.assertEquals('KR', krs[0].name);
    }
    
    @isTest
    static void getTargetTypesTest(){
        Test.startTest();
        List<String> types = OKRController.getTargetTypes();
        Test.stopTest();
        System.assertNotEquals(0, types.size());
    }
    
    @isTest
    static void getTargetStatusToMeasureTest(){
        User testUser = [SELECT Id FROM User WHERE Alias = 'tuser' LIMIT 1];
        
        Task t = new Task(Subject='Call', Status='Completed', TaskSubtype='Call', Priority='Normal', OwnerId=testUser.Id);
        insert t;
        
        Opportunity opp = new Opportunity(Name='Test Opp', StageName='Closed Won', CloseDate=Date.today());
        insert opp;
        
        Account acc = new Account(Name='Test Acc');
        insert acc;
        Contract c = new Contract(AccountId=acc.Id, Status='Draft', StartDate=Date.today(), ContractTerm=12, Type__c='Vendor Contract');
        insert c;
        
        Event e = new Event(Subject='Meeting', DurationInMinutes=60, ActivityDateTime=DateTime.now());
        insert e;

        Test.startTest();

        List<String> calls = OKRController.getTargetStatusToMeasure('Calls');
        System.assert(calls.contains(t.Status), 'Calls options should contain the actual Task status "Completed"');
        
        List<String> opps = OKRController.getTargetStatusToMeasure('Opportunities');
        System.assert(opps.contains(opp.StageName), 'Opportunities options should contain the actual Opportunity Stage "Closed Won"');

        List<String> contracts = OKRController.getTargetStatusToMeasure('Contracts');
        System.assert(contracts.contains(c.Type__c), 'Contracts options should contain the actual Contract Type "Vendor Contract"');
        
        List<String> events = OKRController.getTargetStatusToMeasure('Events');
        System.assert(events.contains(e.Subject), 'Events options should contain the actual Event Subject "Meeting"');
        
        List<String> surveys = OKRController.getTargetStatusToMeasure('Surveys');
        System.assertNotEquals(0, surveys.size());

        List<String> reviews = OKRController.getTargetStatusToMeasure('Reviews');
        System.assertNotEquals(0, reviews.size()); 
        
        List<String> leads = OKRController.getTargetStatusToMeasure('Leads');
        System.assertEquals(1, leads.size());

        Test.stopTest();
    }

    @isTest
    static void reloadKRsTest(){
        User testUser = [SELECT Id FROM User WHERE Alias = 'tuser' LIMIT 1];
        Objective__c obj = new Objective__c(Name='Obj', Simple_Name__c='Obj', Assigned_to__c=testUser.Id, Objective_Year__c=2025);
        insert obj;
        Key_Result__c kr = new Key_Result__c(Objective__c=obj.Id, Simple_Name__c='KR');
        insert kr;

        List<Target__c> targets = new List<Target__c>();
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Calls', Status_to_Measure__c='Completed', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Opportunities', Status_to_Measure__c='Closed Won', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Contracts', Status_to_Measure__c='Vendor Contract', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Leads', Status_to_Measure__c='Web', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Events', Status_to_Measure__c='Meeting', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Google Reviews', Status_to_Measure__c='', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Surveys', Status_to_Measure__c='Sent', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Reviews', Status_to_Measure__c='Submitted', Needed_Value__c=5, Current_Value__c=0)); 
        targets.add(new Target__c(Key_Result__c=kr.Id, Type__c='Case Studies', Status_to_Measure__c='In Review', Needed_Value__c=5, Current_Value__c=0)); 
        insert targets;
        
        Task t = new Task(Subject='Call', Status='Completed', TaskSubtype='Call', WhatId=targets[0].Id); 
        insert t;
        
        Opportunity opp = new Opportunity(Name='Opp', StageName='Closed Won', CloseDate=Date.today(), Target__c=targets[1].Id);
        insert opp;
        
        Account acc = new Account(Name='Test Acc');
        insert acc;
        Contract c = new Contract(AccountId=acc.Id, Status='Draft', StartDate=Date.today(), ContractTerm=12, Type__c='Vendor Contract', Target__c=targets[2].Id);
        insert c;
        
        Lead l = new Lead(LastName='Lead', Company='Comp', LeadSource='Web', Target__c=targets[3].Id);
        insert l;
        
        Event e = new Event(Subject='Meeting', DurationInMinutes=60, ActivityDateTime=DateTime.now(), WhatId=targets[4].Id);
        insert e;

        Google_Review__c gr = new Google_Review__c(Name='GR', Target__c=targets[5].Id, Author_Email__c='testemail@example.com');
        insert gr;
        
        Survey__c s = new Survey__c(Name='Survey', Status__c='Sent', Target__c=targets[6].Id, Respondent_Email__c = 'testemail@example.com');
        insert s;
        
        Review__c r = new Review__c(Name='Review', Status__c='Submitted', Target__c=targets[7].Id, Review_Date__c=Date.today(), Reviewer_Email__c='testemail@example.com');
        insert r;
        
        Case_Study__c cs = new Case_Study__c(Name='CS', Status__c='In Review', Target__c=targets[8].Id);
        insert cs;
        
        Test.startTest();
        OKRController.reloadKRs();
        Test.stopTest();
        
        List<Target__c> updatedTargets = [SELECT Id, Current_Value__c, Type__c FROM Target__c WHERE Id IN :targets];
        for(Target__c upT : updatedTargets){
            System.assertEquals(1, upT.Current_Value__c, 'Target count mismatch for type: ' + upT.Type__c);
        }
    }
}