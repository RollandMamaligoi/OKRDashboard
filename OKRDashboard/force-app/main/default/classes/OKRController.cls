public with sharing class OKRController {
    public class ObjectiveWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public Decimal year;
        @AuraEnabled public Decimal progress;
        @AuraEnabled public List<KeyResultWrapper> keyResults;
        @AuraEnabled public Boolean hasKeyResults = false;
    }

    public class KeyResultWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public Decimal progress;
        @AuraEnabled public List<TargetWrapper> targets;
    }

    public class TargetWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String type;
        @AuraEnabled public Decimal target;
        @AuraEnabled public Decimal current;
        @AuraEnabled public String statusToMeasure;
        @AuraEnabled public String name;
    }

    @AuraEnabled(cacheable=true)
    public static List<ObjectiveWrapper> getUserObjectives(Id userId, Decimal year){

        List<Objective__c> Objectives = [
            SELECT Id, Name, Completion_Percentage__c, Objective_Year__c, Simple_Name__c
            FROM Objective__c
            WHERE Assigned_to__c = :userId
            AND Objective_Year__c = :year
            ORDER BY CreatedDate DESC
        ];

        Map<Id, List<Key_Result__c>> keyResultsByObjective = new Map<Id, List<Key_Result__c>>();
        Map<Id, List<Target__c>> targetsByKeyResult = new Map<Id, List<Target__c>>();

        List<Key_Result__c> keyResults = [
            SELECT Id, Name, Completed_Percentage__c, Objective__c, Simple_Name__c
            FROM Key_Result__c
            WHERE Objective__c IN :Objectives
        ];

        List<Target__c> targets = [
            SELECT Id, Key_Result__c, Type__c, Needed_Value__c, Current_Value__c, Status_to_Measure__c
            FROM Target__c
            WHERE Key_Result__c IN :keyResults
        ];

        List<ObjectiveWrapper> objWrapper = new List<ObjectiveWrapper>();

        for(Target__c target : targets){
            if(!targetsByKeyResult.containsKey(target.Key_Result__c)){
                targetsByKeyResult.put(target.Key_Result__c, new List<Target__c>());
            }
            targetsByKeyResult.get(target.Key_Result__c).add(target);
        }

        for(Key_Result__c keyResult : keyResults){
            if(!keyResultsByObjective.containsKey(keyResult.Objective__c)){
                keyResultsByObjective.put(keyResult.Objective__c, new List<Key_Result__c>());
            }
            keyResultsByObjective.get(keyResult.Objective__c).add(keyResult);

        }
        for(Objective__c objective : Objectives){
            ObjectiveWrapper o = new ObjectiveWrapper();
            o.id = objective.Id;
            o.name = objective.Simple_Name__c;
            o.year = Integer.valueOf(objective.Objective_Year__c);
            o.progress = objective.Completion_Percentage__c != null ? objective.Completion_Percentage__c : 0;
            o.keyResults = new List<KeyResultWrapper>();
            if(keyResultsByObjective.containsKey(objective.Id)){
                for(Key_Result__c keyResult : keyResultsByObjective.get(objective.Id)){
                    KeyResultWrapper kr = new KeyResultWrapper();
                    kr.id = keyResult.Id;
                    kr.name = keyResult.Simple_Name__c;
                    kr.progress = (keyResult.Completed_Percentage__c != null) ? keyResult.Completed_Percentage__c : 0;
                    if(targetsByKeyResult.containsKey(keyResult.Id)){
                        kr.targets = new List<TargetWrapper>();
                        for(Target__c target : targetsByKeyResult.get(keyResult.Id)){
                            TargetWrapper t = new TargetWrapper();
                            t.id = target.Id;
                            t.type = target.Type__c;
                            t.target = target.Needed_Value__c;
                            t.current = target.Current_Value__c;
                            t.statusToMeasure = target.Status_to_Measure__c;
                            kr.targets.add(t);
                        }
                    }
                    o.keyResults.add(kr);
                }
            }
            if(o.keyResults.size() > 0)
                o.hasKeyResults = true;
            objWrapper.add(o);
        }
        return objWrapper;
    }

    @AuraEnabled(cacheable=true)
    public static List<User> getUsers(){
        return [
            SELECT Id, Name
            FROM User
            WHERE IsActive = true
            ORDER BY Name];
    }

    @AuraEnabled
    public static Id createObjective(String name, String description, Id assignedTo, Decimal year){
        String detailedName = year.toString() + ' - ' + name;
        Objective__c newObjective;
        try {
            newObjective = new Objective__c(
                Name = detailedName, 
                Simple_Name__c = name,
                Description__c = description, 
                Assigned_to__c = assignedTo,
                Objective_Year__c = year
                );
            insert newObjective;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return newObjective.Id;
    }

    @AuraEnabled
    public static Id createKeyResult(Id objectiveId, String name){
        Objective__c obj = [SELECT Id, Name FROM Objective__c WHERE Id = :objectiveId LIMIT 1];
        
        String updatedName = obj.Name + ': ' + name;
        Key_Result__c newKeyResult;
        try {
            newKeyResult = new Key_Result__c(
                Name = updatedName, 
                Simple_Name__c = name,
                Objective__c = objectiveId
            );
            insert newKeyResult;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return newKeyResult.Id;
    }


    @AuraEnabled
    public static Id createSurvey(Id targetId, String name, String respEmail, String status, Date surveyDate, String description){
        
        Survey__c newSurvey = new Survey__c(
            Name = name,
            Respondent_Email__c = respEmail,
            Status__c = status, //picklist
            Survey_Date__c = surveyDate,
            Description__c = description,
            Target__c = targetId
        );
        insert newSurvey;
        Target__c t = [SELECT Id, Status_to_Measure__c, Needed_Value__c, Current_Value__c 
        FROM Target__c 
        WHERE Id = :targetId 
        AND Completed__c = false LIMIT 1];

        Integer completedSurveys = [SELECT COUNT() FROM Survey__c WHERE Target__c = :targetId AND Status__c = :t.Status_to_Measure__c];
    
        if(t != null){
            if(completedSurveys >= t.Needed_Value__c){
                t.Current_Value__c = t.Needed_Value__c;
            }
            else t.Current_Value__c = completedSurveys;
            update t;
        }
        return newSurvey.Id;
    }

    @AuraEnabled
    public static Id createReview(Id targetId, String name, Date revDate, String status, String description, String email){

        Review__c newReview = new Review__c(
            Name = name,
            Review_Date__c = revDate,
            Status__c = status, //picklist
            Target__c = targetId,
            Reviewer_Email__c = email,
            Description__c = description
        );
        insert newReview;
        Target__c t = [SELECT Id, Needed_Value__c, Current_Value__c, Status_to_Measure__c 
        FROM Target__c 
        WHERE Id = :targetId
        AND Completed__c = false];
        Integer completedReviews = [SELECT COUNT() FROM Review__c WHERE Target__c = :targetId AND Status__c = :t.Status_to_Measure__c];
        if(t != null){
            if(completedReviews >= t.Needed_Value__c){
                t.Current_Value__c = t.Needed_Value__c;
            }
            else t.Current_Value__c = completedReviews;
            update t;
        }
        return newReview.Id;

    }

    @AuraEnabled
    public static Id createGoogleRev(Id targetId, String name, String comment, Date d, String authName, String rating, String authEmail){

        Google_Review__c newGoogleRev = new Google_Review__c(
            Name = name,
            Comment__c = comment,
            Google_Review_Date__c = d,
            Author_Name__c = authName,
            Author_Email__c = authEmail,
            Rating__c = rating, //picklist
            Target__c = targetId
        );
        insert newGoogleRev;

        Integer completedGoogleReviews = [SELECT COUNT() FROM Google_Review__c WHERE Target__c = :targetId];
        Target__c t = [SELECT Id, Completed__c, Current_Value__c, Needed_Value__c, Status_to_Measure__c 
        FROM Target__c
        WHERE Id = :targetId
        AND Completed__c = false];
        if(t != null){
            if(completedGoogleReviews >= t.Needed_Value__c){
                t.Current_Value__c = t.Needed_Value__c;
            }
            else t.Current_Value__c = completedGoogleReviews;
            update t;
        }
        return newGoogleRev.Id;
    }

    @AuraEnabled
    public static Id createCaseStudy(Id targetId, String name, Date d, String status, String type, String description){

        
        Case_Study__c newCaseStudy = new Case_Study__c(
            Name = name,
            Case_Study_Date__c = d,
            Status__c = status, //picklist
            Type__c = type, //picklist
            Description__c = description,
            Target__c = targetId
        );
        insert newCaseStudy;
        Target__c t = [SELECT Id, Status_to_Measure__c, Needed_Value__c, Current_Value__c, Completed__c 
        FROM Target__c 
        WHERE Id = :targetId
        AND Completed__c = false];
        Integer completedCaseStudies = [SELECT COUNT() FROM Case_Study__c WHERE Target__c = :targetId AND Status__c = :t.Status_to_Measure__c];
        if(t != null){
            if(completedCaseStudies >= t.Needed_Value__c){
                t.Current_Value__c = t.Needed_Value__c;
            }
            else t.Current_Value__c = completedCaseStudies;
            update t;
        }
        return newCaseStudy.Id;
    }

    @AuraEnabled
    public static Id createTarget(Id krId, Decimal Target, String Type, String To_Measure){
        Key_Result__c kr = [SELECT Id, Name FROM Key_Result__c WHERE Id = :krId LIMIT 1];
        Target__c newTarget = new Target__c(
            Key_Result__c = krId,
            Needed_Value__c = Target,
            Current_Value__c = 0,
            Type__c = Type, //picklist
            Status_to_Measure__c = To_Measure, //picklist
            Name = kr.Name + ' - ' + Type
        );
        insert newTarget;
        return newTarget.Id;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getTargetTypes(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Target__c.Type__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getTargetStatusToMeasure(String targetType){
        List<String> values = new List<String>();
        switch on targetType {
            when  'Surveys'{
                return getSurveyStatusTypes();
            }
            when 'Reviews'{
                return getReviewStatusTypes();
            }
            when 'Case Studies'{
                return getCSStatusTypes();
            }
            when 'Google Reviews'{
                return values; //no status to measure for google reviews
            }
            when 'Calls'{
                values.add('Not Started');
                values.add('Completed');
                values.add('In Progress');
                values.add('Deffered');
                return values;
            }
            when 'Opportunities'{
                values.add('Negotiation/Review');
                values.add('Proposal/Price Quote');
                values.add('Closed Won');
                values.add('Closed Lost');
                values.add('Perception Analysis');
                values.add('Value Proposition');
                return values;
            }
            when 'Events'{
                values.add('Email');
                values.add('Meeting');
                values.add('Call');
                values.add('Other');
                return values;
            }
            when 'Contracts'{
                values.add('Customer Contract');
                values.add('Non-Disclosure Agreement');
                values.add('Statement of Work');
                values.add('Vendor Contract');
                values.add('Other');
                return values;
            }
            when 'Leads'{
                values.add('Web');
                return values;
            }
            when else {
                return values;
            }
        }
    }


    @AuraEnabled(cacheable=true)
    public static List<String> getSurveyStatusTypes(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Survey__c.Status__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getReviewStatusTypes(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Review__c.Status__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getCSStatusTypes(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Case_Study__c.Status__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getCSTypes(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Case_Study__c.Type__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }


    @AuraEnabled(cacheable=true)
    public static List<String> getGoogleRevRatings(){
        List<String> values = new List<String>();

        for (Schema.PicklistEntry entry : Google_Review__c.Rating__c.getDescribe().getPicklistValues()) {
            values.add(entry.getValue());
        }
        return values;
    }


    @AuraEnabled
    public static List<TargetWrapper> getTargetsRelatedToType(String targetType, Id assignedTo, Decimal year){
        Map<Id, String> krNamesById = new Map<Id, String>();
        List<Key_Result__c> krs = [
            SELECT Id, Name
            FROM Key_Result__c
            WHERE Objective__r.Assigned_to__c = :assignedTo
            AND Objective__r.Objective_Year__c = :year
        ];
        List<Target__c> targets = [
            SELECT Id, Key_Result__c, Type__c, Status_to_Measure__c, Needed_Value__c, Current_Value__c, Name
            FROM Target__c
            WHERE Type__c = :targetType
            AND Key_Result__c IN :krs
        ];
        List<TargetWrapper> targetWraps = new List<TargetWrapper>();
        for(Target__c target : targets){
            TargetWrapper tWrap = new TargetWrapper();
            tWrap.id = target.Id;
            tWrap.type = target.Type__c;
            tWrap.target = target.Needed_Value__c;
            tWrap.current = target.Current_Value__c;
            tWrap.statusToMeasure = target.Status_to_Measure__c;
            tWrap.name = target.Name;
            targetWraps.add(tWrap);
        }
        return targetWraps;
    }

    @AuraEnabled
    public static List<KeyResultWrapper> getKRs(Id objId){
        List<KeyResultWrapper> krs = new List<KeyResultWrapper>();
        List<Key_Result__c> krsFromDB = [
            SELECT Id, Simple_Name__c
            FROM Key_Result__c
            WHERE Objective__c = :objId
        ];
        for(Key_Result__c krFromDB : krsFromDB){
            KeyResultWrapper kr = new KeyResultWrapper();
            kr.id = krFromDB.Id;
            kr.name = krFromDB.Simple_Name__c;
            krs.add(kr);
        }
        return krs;
    }

@AuraEnabled
    public static void reloadKRs() {
        List<Target__c> targets = [
            SELECT Id, Status_to_Measure__c, Needed_Value__c,
                   Current_Value__c, Completed__c
            FROM Target__c
            WHERE Completed__c = false
        ];

        if (targets.isEmpty()) return;

        Map<Id, Target__c> targetsById = new Map<Id, Target__c>(targets);
        Set<Id> targetIds = targetsById.keySet();

        Map<Id, Integer> counts = new Map<Id, Integer>();

        countTasks(targetsById, targetIds, counts);
        countOpportunities(targetsById, targetIds, counts);
        countContracts(targetsById, targetIds, counts);
        countLeads(targetsById, targetIds, counts);
        countEvents(targetsById, targetIds, counts);
        countGoogleReviews(targetIds, counts);
        countSurveys(targetsById, targetIds, counts);
        countReviews(targetsById, targetIds, counts);
        countCaseStudies(targetsById, targetIds, counts);
        List<Target__c> toUpdate = new List<Target__c>();
        for (Target__c t : targets) {
            Integer cnt = counts.get(t.Id);
            if (cnt == null) cnt = 0;

            Decimal capped = Math.min(cnt, t.Needed_Value__c);
            Boolean completed = capped >= t.Needed_Value__c;

            if (t.Current_Value__c != capped || t.Completed__c != completed) {
                t.Current_Value__c = capped;
                toUpdate.add(t);
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private static void countTasks(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Task t : [
            SELECT WhatId, Status
            FROM Task
            WHERE WhatId IN :targetIds
            AND TaskSubtype = 'Call'
        ]) {
            Target__c target = targetsById.get(t.WhatId);
            if (target != null && t.Status == target.Status_to_Measure__c) {
                counts.put(t.WhatId, (counts.containsKey(t.WhatId) ? counts.get(t.WhatId) : 0) + 1);
            }
        }
    }

    private static void countOpportunities(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Opportunity o : [
            SELECT Target__c, StageName
            FROM Opportunity
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(o.Target__c);
            if (target != null && o.StageName == target.Status_to_Measure__c) {
                counts.put(o.Target__c, (counts.containsKey(o.Target__c) ? counts.get(o.Target__c) : 0) + 1);
            }
        }
    }

    private static void countContracts(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Contract c : [
            SELECT Target__c, Type__c
            FROM Contract
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(c.Target__c);
            if (target != null && c.Type__c == target.Status_to_Measure__c) {
                counts.put(c.Target__c, (counts.containsKey(c.Target__c) ? counts.get(c.Target__c) : 0) + 1);
            }
        }
    }

    private static void countLeads(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Lead l : [
            SELECT Target__c, LeadSource
            FROM Lead
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(l.Target__c);
            if (target != null && l.LeadSource == target.Status_to_Measure__c) {
                counts.put(l.Target__c, (counts.containsKey(l.Target__c) ? counts.get(l.Target__c) : 0) + 1);
            }
        }
    }

    private static void countEvents(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Event e : [
            SELECT WhatId, Subject
            FROM Event
            WHERE WhatId IN :targetIds
        ]) {
            Target__c target = targetsById.get(e.WhatId);
            if (target != null && e.Subject == target.Status_to_Measure__c) {
                counts.put(e.WhatId, (counts.containsKey(e.WhatId) ? counts.get(e.WhatId) : 0) + 1);
            }
        }
    }

    private static void countGoogleReviews(
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Google_Review__c g : [
            SELECT Target__c
            FROM Google_Review__c
            WHERE Target__c IN :targetIds
        ]) {
            counts.put(g.Target__c, (counts.containsKey(g.Target__c) ? counts.get(g.Target__c) : 0) + 1);
        }
    }

    private static void countSurveys(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Survey__c s : [
            SELECT Target__c, Status__c
            FROM Survey__c
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(s.Target__c);
            if (target != null && s.Status__c == target.Status_to_Measure__c) {
                counts.put(s.Target__c, (counts.containsKey(s.Target__c) ? counts.get(s.Target__c) : 0) + 1);
            }
        }
    }

    private static void countReviews(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Review__c r : [
            SELECT Target__c, Status__c
            FROM Review__c
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(r.Target__c);
            if (target != null && r.Status__c == target.Status_to_Measure__c) {
                counts.put(r.Target__c, (counts.containsKey(r.Target__c) ? counts.get(r.Target__c) : 0) + 1);
            }
        }
    }

    private static void countCaseStudies(
        Map<Id, Target__c> targetsById,
        Set<Id> targetIds,
        Map<Id, Integer> counts
    ) {
        for (Case_Study__c cs : [
            SELECT Target__c, Status__c
            FROM Case_Study__c
            WHERE Target__c IN :targetIds
        ]) {
            Target__c target = targetsById.get(cs.Target__c);
            if (target != null && cs.Status__c == target.Status_to_Measure__c) {
                counts.put(cs.Target__c, (counts.containsKey(cs.Target__c) ? counts.get(cs.Target__c) : 0) + 1);
            }
        }
    }
}