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

% secdeva_test_expectMissing(Title, Missing): whether the control misses planned evidence.
secdeva_test_expectMissing("PE1 Planned document is archived", "yes").
secdeva_test_expectMissing("PE2 Planned document is approved and an old one is archived", "no").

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

secdeva_test_failure(Title, "explanation does not say that planned evidence is missing") :-
    secdeva_test_expectMissing(Title, "yes"),
    field(Control, "title", Title),
    not field(Control, "base/fieldTypes/assessmentExplanation", "The control is in scope, but some of its planned evidence is missing").

secdeva_test_failure(Title, "the archived document is not notApplicable") :-
    Title = ("PE1 Archived document"; "PE2 Archived document"),
    field(Document, "title", Title),
    not field(Document, "base/fieldTypes/assessment", "notApplicable").

result((Title, Failure)) :- secdeva_test_failure(Title, Failure).
