import { LightningElement, track, wire } from 'lwc';
import getUserObjectives from '@salesforce/apex/OKRController.getUserObjectives';
import getUsers from '@salesforce/apex/OKRController.getUsers'
import createObjective from '@salesforce/apex/OKRController.createObjective';
import createKeyResult from '@salesforce/apex/OKRController.createKeyResult';
import { refreshApex } from '@salesforce/apex';
import USER_ID from '@salesforce/user/Id';
import getCSStatusTypes from '@salesforce/apex/OKRController.getCSStatusTypes';
import getCSTypes from '@salesforce/apex/OKRController.getCSTypes';
import getReviewStatusTypes from '@salesforce/apex/OKRController.getReviewStatusTypes';
import getSurveyStatusTypes from '@salesforce/apex/OKRController.getSurveyStatusTypes';
import getGoogleRevRatings from '@salesforce/apex/OKRController.getGoogleRevRatings';
import createSurvey from '@salesforce/apex/OKRController.createSurvey';
import createReview from '@salesforce/apex/OKRController.createReview';
import createGoogleRev from '@salesforce/apex/OKRController.createGoogleRev';
import createCaseStudy from '@salesforce/apex/OKRController.createCaseStudy';
import getTargetsRelatedToType from '@salesforce/apex/OKRController.getTargetsRelatedToType';
import reloadKRs from '@salesforce/apex/OKRController.reloadKRs';
import getTargetTypes from '@salesforce/apex/OKRController.getTargetTypes';
import getKRs from '@salesforce/apex/OKRController.getKRs';
import getTargetStatusToMeasure from '@salesforce/apex/OKRController.getTargetStatusToMeasure';
import createTarget from '@salesforce/apex/OKRController.createTarget';

export default class OKRDashboard extends LightningElement {
    showObjectivesModal = false;
    showKRModal = false;
    showSurveyModal = false;
    showReviewModal = false;
    showGoogleRevModal = false;
    showCSModal = false;
    dateSelected;
    @track yearOptions = [];

    newKeyResultName;
    selectedTarget;

    krType;
    krTypeOptions = [];
    CSStatusTypes = [];
    CSTypes = [];
    reviewStatusTypes = [];
    surveyStatusTypes = [];
    contractStatus = [];
    googleRevRatings = [];

    @track relatedTargets = [];
    @track relatedTargetStatusToMeasure = [];
    targetTypes = [];
    selectedTargetType;
    targetValue;
    selectedTargetId;
    selectedTargetStatusToMeasure;
    showTargetModal = false;

    @track KRs = [];
    @track KROptions = [];
    @track krList = [];
    selectedKR;

    userId = USER_ID;
    users;
    newName;
    newDescription;
    newObjectiveYear;
    newObjectiveId;
    newKeyResultName;
    newKeyResultTarget;

    surveyObjId;
    surveyName;
    surveyEmail;
    surveyStatus;
    surveyDate;
    surveyDesc

    reviewObjId;
    reviewName;
    reviewEmail;
    reviewStatus;
    reviewDate;
    reviewDesc;

    googleRevObjId;
    googleRevName;
    googleRevEmail;
    googleRevAuthName;
    googleRevDate;
    googleRevComm;
    googleRevRating;

    CSObjId;
    CSName;
    CSDate;
    CSStatus;
    CSType;
    CSDesc;

    async getTargetStatusToMeasure() {
        if (!this.selectedTargetType) {
            this.relatedTargetStatusToMeasure = [];
            return;
        }

        try {
            const result = await getTargetStatusToMeasure({
                targetType: this.selectedTargetType
            });
            this.relatedTargetStatusToMeasure = (result || []).map(status => ({
                label: status,
                value: status
            }));
        } catch (error) {
            console.error('Error loading status to measure', error);
            this.relatedTargetStatusToMeasure = [];
        }
    }
    handleTargetStatusToMeasureChange(event) {
        this.selectedTargetStatusToMeasure = event.detail.value;
    }

    async handleTargetTypeChange(event) {
        this.selectedTargetType = event.detail.value;
        await this.getTargetStatusToMeasure();
    }

    handleTargetIdChange(event) {
        this.selectedTargetId = event.detail.value;
    }

    handleCreateTarget() {
        createTarget({
            krId: this.selectedKR,
            Target: this.targetValue,
            Type: this.selectedTargetType,
            To_Measure: this.selectedTargetStatusToMeasure
        }).then(result => {
            this.selectedKR = null;
            this.targetValue = null;
            this.selectedTargetType = null;
            this.selectedTargetStatusToMeasure = null;
            this.showTargetModal = false;
            this.newObjectiveId = null;
            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error('Error creating target', error);
        });
    }

    handleTargetValueChange(event) {
        this.targetValue = event.detail.value;
    }

    handleKRNameChange(event) {
        this.newKeyResultName = event.detail.value;
    }

    handleChangeKRType(event) {
        this.krType = event.detail.value;
    }

    handleSurveyObjChange(event) {
        this.surveyObjId = event.detail.value;
    }

    handleSurveyNameChange(event) {
        this.surveyName = event.detail.value;
    }

    handleSurveyEmailChange(event) {
        this.surveyEmail = event.detail.value;
    }

    handleSurveyStatusChange(event) {
        this.surveyStatus = event.detail.value;
    }

    handleSurveyDateChange(event) {
        this.surveyDate = event.detail.value;
    }

    handleSurveyDescription(event) {
        this.surveyDesc = event.detail.value;
    }

    handleReviewObjChange(event) {
        this.reviewObjId = event.detail.value;
    }

    handleReviewNameChange(event) {
        this.reviewName = event.detail.value;
    }

    handleGoogleAuthNameChange(event) {
        this.googleRevAuthName = event.detail.value;
    }

    handleReviewEmailChange(event) {
        this.reviewEmail = event.detail.value;
    }

    handleReviewStatusChange(event) {
        this.reviewStatus = event.detail.value;
    }

    handleReviewDateChange(event) {
        this.reviewDate = event.detail.value;
    }

    handleReviewDescription(event) {
        this.reviewDesc = event.detail.value;
    }

    handleGoogleRevObjChange(event) {
        this.googleRevObjId = event.detail.value;
    }

    handleGoogleRevNameChange(event) {
        this.googleRevName = event.detail.value;
    }

    handleGoogleRevEmailChange(event) {
        this.googleRevEmail = event.detail.value;
    }

    handleGoogleRevNameChange(event) {
        this.googleRevName = event.detail.value;
    }

    handleGoogleRevDateChange(event) {
        this.googleRevDate = event.detail.value;
    }

    handleGoogleRevDesc(event) {
        this.googleRevComm = event.detail.value;
    }

    handleGoogleRevRatingChange(event) {
        this.googleRevRating = event.detail.value;
    }

    handleCSObjChange(event) {
        this.CSObjId = event.detail.value;
    }

    handleCSNameChange(event) {
        this.CSName = event.detail.value;
    }

    handleCSDateChange(event) {
        this.CSDate = event.detail.value;
    }

    handleCSStatusChange(event) {
        this.CSStatus = event.detail.value;
    }

    handleCSTypeChange(event) {
        this.CSType = event.detail.value;
    }

    handleCSDescChange(event) {
        this.CSDesc = event.detail.value;
    }

    handleCreateCS() {
        if (!this.CSName) {
            console.error('Review Name is required');
            return;
        }

        if (!this.CSStatus) {
            console.error('Status is required');
            return;
        }

        if (!this.CSType) {
            console.error('Type is required');
            return;
        }

        createCaseStudy({
            targetId: this.selectedTargetId,
            name: this.CSName,
            d: this.CSDate,
            status: this.CSStatus,
            type: this.CSType,
            description: this.CSDesc

        }).then(result => {
            this.selectedTargetId = null;
            this.CSRevName = null;
            this.CSDate = null;
            this.CSStatus = null;
            this.CSType = null;
            this.CSDesc = null;
            this.showCSModal = false;

            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error(error);
        })
    }

    handleCreateGoogleRev() {
        if (!this.googleRevName) {
            console.error('Review Name is required');
            return;
        }

        if (!this.googleRevEmail) {
            console.error('Email is required');
            return;
        }

        if (!this.googleRevRating) {
            console.error('Rating is required');
            return;
        }

        createGoogleRev({
            targetId: this.selectedTargetId,
            name: this.googleRevName,
            comment: this.googleRevComm,
            d: this.googleRevDate,
            authName: this.googleRevAuthName,
            rating: this.googleRevRating,
            authEmail: this.googleRevEmail
        }).then(result => {
            this.selectedTargetId = null;
            this.googleRevName = null;
            this.googleRevDate = null;
            this.googleRevComm = null;
            this.googleRevRating = null;
            this.googleRevEmail = null;
            this.googleRevAuthName = null;
            this.showGoogleRevModal = false;

            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error(error);
        })
    }

    handleCreateReview() {

        if (!this.reviewName) {
            console.error('Review Name is required');
            return;
        }

        if (!this.reviewEmail) {
            console.error('Email is required');
            return;
        }

        if (!this.reviewStatus) {
            console.error('Status is required');
            return;
        }

        createReview({
            targetId: this.selectedTargetId,
            name: this.reviewName,
            revDate: this.reviewDate,
            status: this.reviewStatus,
            description: this.reviewDesc,
            email: this.reviewEmail
        }).then(result => {
            this.selectedTargetId = null;
            this.reviewObjId = null;
            this.reviewName = null;
            this.reviewDate = null;
            this.reviewStatus = null;
            this.reviewDesc = null;
            this.reviewEmail = null;
            this.showReviewModal = false;

            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error(error);
        })

    }

    handleCreateSurvey() {

        if (!this.surveyName) {
            console.error('Survey Name is required');
            return;
        }

        if (!this.surveyEmail) {
            console.error('Email is required');
            return;
        }

        if (!this.surveyStatus) {
            console.error('Status is required');
            return;
        }

        createSurvey({
            targetId: this.selectedTargetId,

            name: this.surveyName,
            respEmail: this.surveyEmail,
            status: this.surveyStatus,
            surveyDate: this.surveyDate,
            description: this.surveyDesc
        }).then(result => {
            this.selectedTargetId = null;
            this.surveyName = null;
            this.surveyEmail = null;
            this.surveyStatus = null;
            this.surveyDate = null;
            this.surveyDesc = null;
            this.showSurveyModal = false;
            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error(error);
        })
    }


    @wire(getUserObjectives, { userId: '$userId', year: '$dateSelected' })
    objectivesWire;

    async loadTargets() {
        if (!this.selectedTargetType) {
            this.relatedTargets = [];
            return;
        }

        try {
            const result = await getTargetsRelatedToType({ targetType: this.selectedTargetType, assignedTo: this.userId, year: this.dateSelected });
            this.relatedTargets = result.map(target => ({
                label: target.name,
                value: target.id
            }));
        } catch (error) {
            console.error('Error loading Targets:', error);
        }
    }

    get objectives() {
        return this.objectivesWire?.data || [];
    }

    get objectiveOptions() {
        if (!this.objectivesWire?.data) return [];

        return this.objectivesWire.data.map(obj => ({
            label: obj.name,
            value: obj.id
        }));
    }

    connectedCallback() {
        const currentYear = new Date().getFullYear();

        this.yearOptions = [];
        for (let i = currentYear - 3; i <= currentYear + 3; i++) {
            this.yearOptions.push({
                label: i.toString(),
                value: i.toString()
            });
        }

        getCSStatusTypes().then(result => {
            this.CSStatusTypes = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });
        getCSTypes().then(result => {
            this.CSTypes = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });

        getReviewStatusTypes().then(result => {
            this.reviewStatusTypes = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });
        getSurveyStatusTypes().then(result => {
            this.surveyStatusTypes = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });
        getGoogleRevRatings().then(result => {
            this.googleRevRatings = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });
        getTargetTypes().then(result => {
            this.targetTypes = result.map(type => ({ label: type, value: type }));
        }).catch(error => {
            console.error(error);
        });
    }

    @wire(getUsers)
    wiredUsers({ error, data }) {
        if (data) {
            this.users = data.map(user => ({ label: user.Name, value: user.Id }));
        } else if (error) {
            console.error(error);
        }
    }

    handleNameChange(event) {
        this.newName = event.target.value;
    }

    handleYearChange(event) {
        this.dateSelected = event.detail.value;
        refreshApex(this.objectivesWire);
    }


    handleUserChange(event) {
        this.userId = event.detail.value;
        refreshApex(this.objectivesWire);
    }



    handleDescriptionChange(event) {
        this.newDescription = event.target.value;
    }


    handleKRTargetChange(event) {
        this.newKeyResultTarget = event.target.value;
    }

    async handleObjectiveChange(event) {
        this.newObjectiveId = event.detail.value;
        this.selectedKR = null;

        try {
            const result = await getKRs({ objId: this.newObjectiveId });
            this.KRs = result || [];
            this.KROptions = (result || []).map(kr => ({
                label: kr.name,
                value: kr.id
            }));
        } catch (error) {
            console.error('Error loading KRs:', error);
            this.KRs = [];
            this.KROptions = [];
        }
    }

    handleSelectedKRChange(event) {
        this.selectedKR = event.detail.value;
    }

    handleObjectiveYearChange(event) {
        this.newObjectiveYear = event.target.value;
    }

    handleMenuSelect(event) {
        const selected = event.detail.value;

        if (selected === 'insertObjective') {
            this.showObjectivesModal = true;
            this.showKRModal = false;
            this.showTargetModal = false;
        } else if (selected === 'insertKeyResult') {
            this.showKRModal = true;
            this.showObjectivesModal = false;
            this.showTargetModal = false;
        }
        else if (selected === 'insertTarget') {
            this.showTargetModal = true;
            this.showObjectivesModal = false;
            this.showKRModal = false;
        }
    }

    async loadKRs() {
        if (!this.newObjectiveId) {
            this.KRs = [];
            this.KROptions = [];
            return;
        }

        try {
            const result = await getKRs({ objId: this.newObjectiveId });

            this.KRs = result || [];
            this.KROptions = (result || []).map(kr => ({
                label: kr.name,
                value: kr.id
            }));
        } catch (error) {
            console.error('Error loading KRs:', error);
            this.KRs = [];
            this.KROptions = [];
        }
    }

    async handleLogSelect(event) {
        const selected = event.detail.value;

        if (selected === 'Survey') {
            this.selectedTarget = null;
            this.selectedTargetType = 'Surveys';
            await this.loadTargets();
            this.showSurveyModal = true;
        }
        if (selected === 'Review') {
            this.selectedTarget = null;
            this.selectedTargetType = 'Reviews';
            await this.loadTargets();
            this.showReviewModal = true;
        }
        if (selected === 'Google Review') {
            this.selectedTarget = null;
            this.selectedTargetType = 'Google Reviews';
            await this.loadTargets()
            this.showGoogleRevModal = true;
        }
        if (selected === 'Case Study') {
            this.selectedTarget = null;
            this.selectedTargetType = 'Case Studies';
            await this.loadTargets();
            this.showCSModal = true;
        }
    }

    handleInsertObjective() {
        createObjective({
            name: this.newName,
            description: this.newDescription,
            assignedTo: this.userId,
            year: this.newObjectiveYear
        }).then(result => {
            this.newName = null;
            this.newDescription = null;
            this.newObjectiveYear = null;
            this.showObjectivesModal = false;
            this.loadTargets();
            return refreshApex(this.objectivesWire);
        }).catch(error => {
            console.error('Error creating objective', error);
        });
    }

    handleInsertKR() {
        if (!this.newObjectiveId) {
            console.error('Objective is required');
            return;
        }
        createKeyResult({
            objectiveId: this.newObjectiveId,
            name: this.newKeyResultName,
        })
            .then(() => refreshApex(this.objectivesWire))
            .then(() => {
                this.newObjectiveId = null;
                this.newKeyResultName = null;
                this.showKRModal = false;
            })
            .catch(error => {
                console.error('Error creating key result', error);
            });
    }

    handleCancel() {
        this.showKRModal = false;
        this.showObjectivesModal = false;
        this.showCSModal = false;
        this.showGoogleRevModal = false;
        this.showReviewModal = false;
        this.showSurveyModal = false;
        this.showTargetModal = false;
    }

    handleReload() {
        reloadKRs()
            .then(() => {
                return refreshApex(this.objectivesWire);
            })
            .catch(error => {
                console.error('Reload failed', error);
            });
    }
}