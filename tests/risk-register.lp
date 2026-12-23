%* Assertion tests for the assessment of the risk register
(secdeva/calculations/registers)

Run from the project root:

    cyberismo calc run tests/risk-register.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are synthetic registers and items in this file. The tests set the
assessment of each risk directly, so they do not depend on the rules of
ismsa/calculations/riskStatus or on the version of ismsa.

The tests cover:
- the assessment and the explanation of a risk register for each kind of risk
  in it: open, in progress, treated, failed, and overridden,
- risks without an assessment, from an ismsa version before 1.17.0,
- a risk that is closed as a duplicate, which does not count,
- a register without items,
- other registers, which still use only the policy checks of their items,
- the next action of a register, which says what to do when no failed item is listed,
- the failed items on the activity pages and the phase pages, which do not
  list an open risk.
*%

% rr_item(Register, Item, Assessment, Checks): Item is a risk in Register. Assessment is
% "none" when the risk has no assessment. Checks says whether the risk fails a policy check.

rr_item(rr_open, rr_open_risk, "notStarted", fails).
rr_item(rr_open, rr_open_done, "ok", passes).
rr_item(rr_undecided, rr_undecided_risk, "open", passes).
rr_item(rr_progress, rr_progress_risk, "inProgress", passes).
rr_item(rr_progress, rr_progress_done, "ok", passes).
rr_item(rr_failed, rr_failed_risk, "notOk", fails).
rr_item(rr_failed, rr_failed_open, "notStarted", fails).
rr_item(rr_failed, rr_failed_done, "ok", passes).
rr_item(rr_override_not_ok, rr_override_not_ok_risk, "notOk", passes).
rr_item(rr_override_ok, rr_override_ok_risk, "ok", fails).
rr_item(rr_ok, rr_ok_risk, "ok", passes).
rr_item(rr_ok, rr_ok_not_applicable, "notApplicable", passes).
rr_item(rr_old_failed, rr_old_failed_risk, "none", fails).
rr_item(rr_old_ok, rr_old_ok_risk, "none", passes).
rr_item(rr_duplicate, rr_duplicate_done, "ok", passes).

rr_expected(rr_open, "inProgress", "Some risks in this register are not analysed, or their treatment is not complete.").
rr_expected(rr_undecided, "inProgress", "Some risks in this register are not analysed, or their treatment is not complete.").
rr_expected(rr_progress, "inProgress", "Some risks in this register are not analysed, or their treatment is not complete.").
rr_expected(rr_failed, "notOk", "There are policy check failures in the items of this register. Fix the policy check failures.").
rr_expected(rr_override_not_ok, "notOk", "Some risks in this register need attention.").
rr_expected(rr_override_ok, "ok", "No risk in this register needs more work.").
rr_expected(rr_ok, "ok", "No risk in this register needs more work.").
rr_expected(rr_old_failed, "notOk", "There are policy check failures in the items of this register. Fix the policy check failures.").
rr_expected(rr_old_ok, "ok", "The register contains items and there are no policy check failures.").
rr_expected(rr_duplicate, "ok", "No risk in this register needs more work.").

base_projectCardType(Register, "secdeva/cardTypes/riskRegister") :- rr_item(Register, _, _, _).
base_projectCardType(Risk, "ismsa/cardTypes/risk") :- rr_item(_, Risk, _, _).
secdeva_registerMember(Risk, Register) :- rr_item(Register, Risk, _, _).
field(Risk, "base/fieldTypes/assessment", Assessment) :- rr_item(_, Risk, Assessment, _), Assessment != "none".
policyCheckFailure(Risk, "Test", "Test check", "Test message") :- rr_item(_, Risk, _, fails).

% The required fields of a risk, so that only the risks with "fails" fail a check

field(Risk, "ismsa/fieldTypes/riskInitialLikelihood", "low") :- rr_item(_, Risk, _, _).
field(Risk, "ismsa/fieldTypes/riskInitialImpact", "low") :- rr_item(_, Risk, _, _).
field(Risk, "ismsa/fieldTypes/riskMitigationStrategy", "accept") :- rr_item(_, Risk, _, _).

% A risk that is closed as a duplicate does not count, even when it fails a check.

base_projectCardType(rr_duplicate_risk, "ismsa/cardTypes/risk").
secdeva_registerMember(rr_duplicate_risk, rr_duplicate).
field(rr_duplicate_risk, "workflowState", "Closed as duplicate").

% A register without items

base_projectCardType(rr_empty, "secdeva/cardTypes/riskRegister").
rr_expected(rr_empty, "open", "The register has no items that apply yet").

% Another register: a requirement with an unfinished assessment does not change the
% assessment of its register, and a failed policy check does.

rr_other(rr_requirements, rr_requirement, passes).
rr_other(rr_failed_requirements, rr_failed_requirement, fails).
rr_expected(rr_requirements, "ok", "The register contains items and there are no policy check failures.").
rr_expected(rr_failed_requirements, "notOk", "There are policy check failures in the items of this register. Fix the policy check failures.").

base_projectCardType(Register, "secdeva/cardTypes/securityRequirementRegister") :- rr_other(Register, _, _).
secdeva_registerMember(Item, Register) :- rr_other(Register, Item, _).
field(Item, "base/fieldTypes/assessment", "inProgress") :- rr_other(_, Item, _).
policyCheckFailure(Item, "Test", "Test check", "Test message") :- rr_other(_, Item, fails).

%
% The assertions
%

secdeva_test_failure(Risk, "the fixture does not have the expected policy checks") :-
    rr_item(_, Risk, _, passes),
    base_policyCheckFailure(Risk, _, _, _).

secdeva_test_failure(Risk, "the fixture does not have the expected policy checks") :-
    rr_item(_, Risk, _, fails),
    not base_policyCheckFailure(Risk, _, _, _).

secdeva_test_failure(Register, "the register does not have the expected assessment") :-
    rr_expected(Register, Assessment, _),
    not field(Register, "base/fieldTypes/assessment", Assessment).

secdeva_test_failure(Register, "the register does not have the expected explanation") :-
    rr_expected(Register, _, Explanation),
    not field(Register, "base/fieldTypes/assessmentExplanation", Explanation).

% The fields come from secdeva_registerAssessment, which pairs the assessment with its
% explanation.

secdeva_test_failure(Register, "secdeva_registerAssessment does not have the expected assessment and explanation") :-
    rr_expected(Register, Assessment, Explanation),
    not secdeva_registerAssessment(Register, Assessment, Explanation).

secdeva_test_failure(Item, "the item is both not OK and not ready") :-
    secdeva_registerItemNotOk(Item, Register),
    secdeva_registerItemNotReady(Item, Register).

% Each register of the test content and of this file has exactly one assessment and
% one explanation.

secdeva_test_failure(Register, "the register does not have exactly one assessment") :-
    secdeva_register(Register),
    #count { A : field(Register, "base/fieldTypes/assessment", A) } != 1.

secdeva_test_failure(Register, "the register does not have exactly one explanation") :-
    secdeva_register(Register),
    #count { E : field(Register, "base/fieldTypes/assessmentExplanation", E) } != 1.

secdeva_test_failure(Register, "secdeva_registerAssessment does not have exactly one result for the register") :-
    secdeva_register(Register),
    #count { A, E : secdeva_registerAssessment(Register, A, E) } != 1.

% The next action. A register with a failed item has none, because the reports list the
% failed items, and a register that is OK has none.

rr_action(Register, "Analyse the open risks, and complete the treatment of the analysed risks.") :-
    rr_expected(Register, "inProgress", _).
rr_action(rr_empty, "Add items to the list.").
rr_action(rr_override_not_ok, "Open the list, and do the work on the risks that need attention.").

secdeva_test_failure(Register, "the register does not have the expected next action") :-
    rr_action(Register, Text),
    not secdeva_evidenceNextAction(Register, Text).

secdeva_test_failure(Register, "the register has a next action that is not expected") :-
    rr_expected(Register, _, _),
    secdeva_evidenceNextAction(Register, Text),
    not rr_action(Register, Text).

% The failed items on the activity pages and the phase pages. A risk is listed when it
% fails a policy check and its assessment is "notOk", or when it has no assessment.

rr_listed(rr_failed_risk; rr_old_failed_risk; rr_failed_requirement).

secdeva_phasePageRegisterShown(Register) :- rr_expected(Register, _, _).
secdeva_activity(rr_activity).
secdeva_countedEvidence(rr_activity, Register) :- rr_expected(Register, _, _).

secdeva_test_failure(Item, "the failed item is not listed on the phase page") :-
    rr_listed(Item),
    not secdeva_registerFailedItem(_, Item, _).

secdeva_test_failure(Item, "the phase page lists an item that is not a failed item") :-
    rr_expected(Register, _, _),
    secdeva_registerFailedItem(Register, Item, _),
    not rr_listed(Item).

secdeva_test_failure(Item, "the failed item is not listed on the activity page") :-
    rr_listed(Item),
    not secdeva_activityFailedItem(rr_activity, _, Item, _).

secdeva_test_failure(Item, "the activity page lists an item that is not a failed item") :-
    secdeva_activityFailedItem(rr_activity, _, Item, _),
    not rr_listed(Item).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).
