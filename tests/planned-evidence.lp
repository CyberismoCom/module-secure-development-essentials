%* Assertion tests for the planned evidence of secdeva

Run from the project root:

    cyberismo calc run tests/planned-evidence.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Planned evidence tests". The tests
find them by title.

The tests cover the rule for ismsa_internalControlMissingEvidence in
secdeva/calculations/evidence: planned evidence with the assessment
"notApplicable", for example an archived document, does not fill the plan.
The test plans a review and a document for each fixture control, in the
same way as the secdeva_evidence facts of the module.
*%

secdeva_evidence("secdeva_test_pe_control-1", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-1", "secdeva_test_pe_document", "Planned document").
secdeva_evidence("secdeva_test_pe_control-2", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-2", "secdeva_test_pe_document", "Planned document").
secdeva_evidence("secdeva_test_pe_control-3", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-3", "secdeva_test_pe_document", "Planned document").
secdeva_evidence("secdeva_test_pe_control-4", "secdeva_test_pe_review", "Planned review").
secdeva_evidence("secdeva_test_pe_control-4", "secdeva_test_pe_threat-model", "Planned threat model").

% secdeva_test_expectMissing(Title, Missing): whether the control misses planned evidence.
secdeva_test_expectMissing("PE1 Planned document is archived", "yes").
secdeva_test_expectMissing("PE2 Planned document is approved and an old one is archived", "no").
secdeva_test_expectMissing("PE3 Only the archived planned document is linked", "yes").
secdeva_test_expectMissing("PE4 Planned threat model is archived and fails a policy check", "yes").

secdeva_test_failure(Title, "missing") :-
    secdeva_test_expectMissing(Title, _),
    not field(_, "title", Title).

secdeva_test_failure(Title, "planned evidence is not missing") :-
    secdeva_test_expectMissing(Title, "yes"),
    field(Control, "title", Title),
    not ismsa_internalControlMissingEvidence(Control).

secdeva_test_failure(Title, "planned evidence is missing") :-
    secdeva_test_expectMissing(Title, "no"),
    field(Control, "title", Title),
    ismsa_internalControlMissingEvidence(Control).

% With ismsa 1.13.1 and later, PE1 and PE4 are "inProgress" because planned evidence is
% missing. The explanation of PE3 depends on the ismsa version, so it is not checked here.
secdeva_test_failure(Title, "explanation does not say that planned evidence is missing") :-
    Title = ("PE1 Planned document is archived"; "PE4 Planned threat model is archived and fails a policy check"),
    field(Control, "title", Title),
    not field(Control, "base/fieldTypes/assessmentExplanation", "The activity is needed, but some of its planned evidence is missing").

% Each archived document must exist and be linked as evidence of its control. Without
% this check, a deleted archived document would still leave planned evidence missing,
% and the tests would pass without any "notApplicable" evidence.
secdeva_test_archivedEvidence("PE1 Archived document", "PE1 Planned document is archived").
secdeva_test_archivedEvidence("PE2 Archived document", "PE2 Planned document is approved and an old one is archived").
secdeva_test_archivedEvidence("PE3 Archived document", "PE3 Only the archived planned document is linked").
secdeva_test_archivedEvidence("PE4 Archived threat model without a classification", "PE4 Planned threat model is archived and fails a policy check").

% An archived threat model is "notApplicable" also when it fails a policy check. The
% failure still shows on the threat model.
secdeva_test_failure(Title, "the archived threat model does not keep its policy check failure") :-
    Title = "PE4 Archived threat model without a classification",
    field(ThreatModel, "title", Title),
    not base_policyCheckFailure(ThreatModel, _, "Classification is a required field", _).

secdeva_test_failure(Title, "missing") :-
    secdeva_test_archivedEvidence(Title, _),
    not field(_, "title", Title).

secdeva_test_failure(Title, "the archived document is not evidence of its activity") :-
    secdeva_test_archivedEvidence(Title, ControlTitle),
    field(Document, "title", Title),
    field(Control, "title", ControlTitle),
    not link(Document, Control, "ismsa/linkTypes/evidences").

secdeva_test_failure(Title, "the archived evidence is not notApplicable") :-
    secdeva_test_archivedEvidence(Title, _),
    field(Document, "title", Title),
    not field(Document, "base/fieldTypes/assessment", "notApplicable").

% The evidence of PE2 that applies is valid, so that PE2 tests the planned evidence and not
% a failing document.
secdeva_test_okEvidence("PE1 Review"; "PE2 Review"; "PE2 Approved document"; "PE4 Review").

secdeva_test_failure(Title, "missing") :-
    secdeva_test_okEvidence(Title),
    not field(_, "title", Title).

secdeva_test_failure(Title, "the evidence is not ok") :-
    secdeva_test_okEvidence(Title),
    field(Card, "title", Title),
    not field(Card, "base/fieldTypes/assessment", "ok").

result((Title, Failure)) :- secdeva_test_failure(Title, Failure).
