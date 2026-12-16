%* Assertion tests for the security gate of a release
(secdeva/calculations/release) and its gate for CI/CD pipelines
and of a security project (secdeva/calculations/securityCheck), and their
gates for CI/CD pipelines (base/calculations/gate)

Run from the project root:

    cyberismo calc run tests/release-gate.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are facts in this file. Each scenario has its own security
project, so that the scopes do not mix. The assessments of the fixture cards
are overrides, so that no other calculation changes them. The internal
controls at the adoption step are facts of secdeva_projectStepControl.

The scenarios:
- pass: a Draft release whose scope is in order, with a deferred issue within
  the deferrable severity, a closed issue above it, and a control that is not
  needed,
- control, requirement, issue: a Draft release blocked by each part. The
  control needs attention, and the requirement is in progress,
- released: a Released release in a project with a blocking control keeps
  the narrow scope,
- override: a blocked Draft release with an explained override,
- noversion: a Draft release without a version,
- openscope: a Draft release with an open review and a blocking control,
- archived: an archived release,
- notrequired: a project without a required adoption step, whose control
  needs attention: the control does not block,
- target: a control at step 2, above the required step 1, needs attention:
  it does not block,
- above: the required adoption step is above the target adoption step,
- noseverity, emptyseverity: the security issue register has no deferrable
  severity, or an empty one. A deferred low issue then blocks,
- unrated: open issues without a valid severity: one in its initial state,
  one in progress, and one with an empty severity. All block,
- scopechecks: two internal controls of ismsa with failing policy checks and
  an assessment that passes: one Not needed without a justification, and one
  with an override to OK without an explanation. They do not block,
- childprogress: a third card of the release is in progress, so the release
  is Open,
- notarget: the project has no target adoption step, so its policy check
  "Target adoption step is a required field" fails, and the security check of
  the project fails too,
- noclass: a Draft release without a classification is blocked, also with
  a card of the release in progress,
- nofields: a Draft release without an owner and a classification is blocked,
- releasedowner: a Released release without an owner fails the policy check
  "Owner is a required field" of ismsa, so it needs attention,
- cardscope: a Draft release without a classification, and a control that
  needs attention: the explanation names the release card,
- cardreview: a Draft release without a classification, and a release review
  that needs attention: the explanation names the review.

Each project has the target adoption step 1 and the required adoption step
1, unless the scenario says otherwise.

Every release with a version has the version 1.0.0, in its own security
project, so each release has the same version as the others. The release
identifier names the project, so it differs.
*%

secdeva_test_scenario(pass; control; requirement; issue; released; override; noversion; openscope; archived; notrequired; target; above; noseverity; emptyseverity; unrated; scopechecks; childprogress; notarget; noclass; nofields; releasedowner; cardscope; cardreview).

% Each scenario: a security project whose issue register has the deferrable
% severity "medium", a
% release with a review and release notes that are OK, a control and a
% requirement that are OK.

secdeva_test_card((S, project), "secdeva/cardTypes/project2", @concatenate("Project ", S)) :- secdeva_test_scenario(S).
secdeva_test_card((S, release), "secdeva/cardTypes/release", "Release") :- secdeva_test_scenario(S).
secdeva_test_card((S, review), "base/cardTypes/review", "Release review") :- secdeva_test_scenario(S).
secdeva_test_card((S, notes), "base/cardTypes/controlledDocument", "Release notes") :- secdeva_test_scenario(S).
secdeva_test_card((S, control), "base/cardTypes/page", "Control") :- secdeva_test_scenario(S).
secdeva_test_card((S, requirement), "ismsa/cardTypes/assessedSecurityRequirement", "Requirement") :- secdeva_test_scenario(S).

field(Card, "cardType", Type) :- secdeva_test_card(Card, Type, _).
field(Card, "container", "project") :- secdeva_test_card(Card, _, _).
field(Card, "title", Title) :- secdeva_test_card(Card, _, Title).
field(Card, "base/fieldTypes/informationClassification", "internal") :-
    secdeva_test_card(Card, _, _),
    Card != (noclass, release), Card != (nofields, release),
    Card != (cardscope, release), Card != (cardreview, release).
% A release needs an owner: without one, it is blocked.
field(Card, "base/fieldTypes/owner", "owner@example.com") :-
    secdeva_test_card(Card, "secdeva/cardTypes/release", _),
    Card != (nofields, release), Card != (releasedowner, release).

% In a project2, the deferrable severity is a field of the security issue register.
secdeva_test_card((S, issues), "secdeva/cardTypes/securityIssueRegister", "Security issues") :- secdeva_test_scenario(S).
field((S, issues), "secdeva/fieldTypes/deferrableSeverity", "medium") :- secdeva_test_scenario(S), S != noseverity, S != emptyseverity.
field((emptyseverity, issues), "secdeva/fieldTypes/deferrableSeverity", "").
secdeva_registerMember(Issue, (S, issues)) :-
    secdeva_test_card(Issue, "secdeva/cardTypes/securityIssue", _),
    Issue = (S, _).
field((S, project), "base/fieldTypes/adoptionStep", "step1") :- secdeva_test_scenario(S), S != notarget.
% A project needs an owner: without one, a policy check of the project fails.
field((S, project), "base/fieldTypes/owner", "owner@example.com") :- secdeva_test_scenario(S).
field((S, project), "secdeva/fieldTypes/requiredAdoptionStep", "step1") :- secdeva_test_scenario(S), S != notrequired, S != above.
field((above, project), "secdeva/fieldTypes/requiredAdoptionStep", "step2").
secdeva_closestProject(Card, (S, project)) :- secdeva_test_card(Card, _, _), Card = (S, _).
parent((S, review), (S, release)) :- secdeva_test_scenario(S).
parent((S, notes), (S, release)) :- secdeva_test_scenario(S).
secdeva_projectStepControl((S, project), (S, control)) :- secdeva_test_scenario(S).

field((S, release), "workflowState", "Draft") :- secdeva_test_scenario(S), S != released, S != archived, S != releasedowner.
field((released, release), "workflowState", "Released").
field((releasedowner, release), "workflowState", "Released").
field((archived, release), "workflowState", "Archived").
field((S, release), "secdeva/fieldTypes/version", "1.0.0") :- secdeva_test_scenario(S), S != noversion.

fieldOverride((S, review), "base/fieldTypes/assessment", "ok") :- secdeva_test_scenario(S), S != openscope, S != cardreview.
fieldOverride((cardreview, review), "base/fieldTypes/assessment", "notOk").
fieldOverride((openscope, review), "base/fieldTypes/assessment", "open").
% The release notes are an approved controlled document, which ismsa assesses as OK.
field((S, notes), "workflowState", "Approved") :- secdeva_test_scenario(S).
field((S, notes), "workflowStateCategory", "closed") :- secdeva_test_scenario(S).
field((S, notes), "base/fieldTypes/owner", "owner@example.com") :- secdeva_test_scenario(S).
field((S, notes), "base/fieldTypes/approver", "approver@example.com") :- secdeva_test_scenario(S).
field((S, notes), "base/fieldTypes/approvalDate", @today) :- secdeva_test_scenario(S).
field((S, notes), "base/fieldTypes/reviewPeriod", 365) :- secdeva_test_scenario(S).
secdeva_test_card((S, notesReview), "base/cardTypes/reviewTask", "Review of the release notes") :- secdeva_test_scenario(S).
parent((S, notesReview), (S, notes)) :- secdeva_test_scenario(S).
field((S, notesReview), "workflowState", "Closed as done") :- secdeva_test_scenario(S).
field((S, notesReview), "workflowStateCategory", "closed") :- secdeva_test_scenario(S).
field((S, notesReview), "base/fieldTypes/owner", "reviewer@example.com") :- secdeva_test_scenario(S).
field((S, notesReview), "base/fieldTypes/lastReviewed", @today) :- secdeva_test_scenario(S).
fieldOverride((S, control), "base/fieldTypes/assessment", "notOk") :- S = (control; released; override; openscope; notrequired; cardscope).
fieldOverride((S, control), "base/fieldTypes/assessment", "ok") :- secdeva_test_scenario(S), S != control, S != released, S != override, S != openscope, S != notrequired, S != cardscope.
fieldOverride((S, requirement), "base/fieldTypes/assessment", "inProgress") :- S = requirement.
fieldOverride((S, requirement), "base/fieldTypes/assessment", "ok") :- secdeva_test_scenario(S), S != requirement.

% pass: a control that is not needed, a deferred issue within the deferrable
% severity, and a closed issue above it.
secdeva_test_card((pass, controlNa), "base/cardTypes/page", "Control not needed").
secdeva_projectStepControl((pass, project), (pass, controlNa)).
fieldOverride((pass, controlNa), "base/fieldTypes/assessment", "notApplicable").

secdeva_test_card((pass, deferred), "secdeva/cardTypes/securityIssue", "Deferred issue").
field((pass, deferred), "workflowState", "Fix deferred").
field((pass, deferred), "secdeva/fieldTypes/severity", "low").

% An issue within the deferrable severity whose fix is not deferred has no
% notification.
secdeva_test_card((pass, low), "secdeva/cardTypes/securityIssue", "Low issue").
field((pass, low), "workflowState", "In progress").
field((pass, low), "secdeva/fieldTypes/severity", "low").

secdeva_test_card((pass, closed), "secdeva/cardTypes/securityIssue", "Closed issue").
field((pass, closed), "workflowState", "Closed as verified").
field((pass, closed), "secdeva/fieldTypes/severity", "critical").

% issue: an issue above the deferrable severity that is not closed.
secdeva_test_card((issue, high), "secdeva/cardTypes/securityIssue", "High issue").
field((issue, high), "workflowState", "In progress").
field((issue, high), "secdeva/fieldTypes/severity", "high").
% A second blocking issue with the same title.
secdeva_test_card((issue, high2), "secdeva/cardTypes/securityIssue", "High issue").
field((issue, high2), "workflowState", "In progress").
field((issue, high2), "secdeva/fieldTypes/severity", "high").
% A deferred issue above the deferrable severity blocks, and has no
% notification.
secdeva_test_card((issue, deferredHigh), "secdeva/cardTypes/securityIssue", "Deferred high issue").
field((issue, deferredHigh), "workflowState", "Fix deferred").
field((issue, deferredHigh), "secdeva/fieldTypes/severity", "high").

% noseverity, emptyseverity: a deferred low issue, which a register with the
% deferrable severity "medium" would allow.
secdeva_test_card((S, deferredLow), "secdeva/cardTypes/securityIssue", "Deferred low issue") :- S = (noseverity; emptyseverity).
field((S, deferredLow), "workflowState", "Fix deferred") :- S = (noseverity; emptyseverity).
field((S, deferredLow), "secdeva/fieldTypes/severity", "low") :- S = (noseverity; emptyseverity).

% unrated: issues without a severity.
secdeva_test_card((unrated, new), "secdeva/cardTypes/securityIssue", "New issue").
field((unrated, new), "workflowState", "New").
field((unrated, new), "workflowStateCategory", "initial").
secdeva_test_card((unrated, open), "secdeva/cardTypes/securityIssue", "Open issue").
field((unrated, open), "workflowState", "In progress").
secdeva_test_card((unrated, empty), "secdeva/cardTypes/securityIssue", "Empty issue").
field((unrated, empty), "workflowState", "In progress").
field((unrated, empty), "secdeva/fieldTypes/severity", "").

% noseverity: an issue without a severity in a register without a deferrable
% severity blocks for one reason only.
secdeva_test_card((noseverity, unrated), "secdeva/cardTypes/securityIssue", "Unrated issue").
field((noseverity, unrated), "workflowState", "In progress").

% scopechecks: internal controls of ismsa whose policy checks fail.
secdeva_test_card((scopechecks, notNeeded), "ismsa/cardTypes/internalControl", "Control not needed").
field((scopechecks, notNeeded), "workflowState", "Not needed").
secdeva_projectStepControl((scopechecks, project), (scopechecks, notNeeded)).
secdeva_test_card((scopechecks, overridden), "ismsa/cardTypes/internalControl", "Control overridden").
field((scopechecks, overridden), "workflowState", "Needed").
fieldOverride((scopechecks, overridden), "base/fieldTypes/assessment", "ok").
secdeva_projectStepControl((scopechecks, project), (scopechecks, overridden)).

% pass: a third card of the release that is not needed does not block.
secdeva_test_card((pass, extra), "base/cardTypes/page", "Release extra").
parent((pass, extra), (pass, release)).
fieldOverride((pass, extra), "base/fieldTypes/assessment", "notApplicable").

% noclass: a third card of the release, in progress, does not change the
% explanation.
secdeva_test_card((noclass, checklist), "base/cardTypes/page", "Release checklist").
parent((noclass, checklist), (noclass, release)).
fieldOverride((noclass, checklist), "base/fieldTypes/assessment", "inProgress").

% childprogress: a third card of the release, in progress.
secdeva_test_card((childprogress, checklist), "base/cardTypes/page", "Release checklist").
parent((childprogress, checklist), (childprogress, release)).
fieldOverride((childprogress, checklist), "base/fieldTypes/assessment", "inProgress").

% target: a control at step 2 that needs attention.
secdeva_test_card((target, control2), "base/cardTypes/page", "Control at step 2").
secdeva_projectStepControl((target, project), (target, control2)).
field((target, control2), "base/fieldTypes/adoptionStep", "step2").
fieldOverride((target, control2), "base/fieldTypes/assessment", "notOk").

% override: the assessment of the release is overridden and explained.
fieldOverride((override, release), "base/fieldTypes/assessment", "ok").
fieldOverride((override, release), "base/fieldTypes/assessmentExplanation", "Accepted by the product owner").

% Assertions

secdeva_test_expect(pass, "ok").
secdeva_test_expect(control, "notOk").
secdeva_test_expect(requirement, "notOk").
secdeva_test_expect(issue, "notOk").
secdeva_test_expect(released, "ok").
secdeva_test_expect(S, "notOk") :- S = (noclass; nofields; releasedowner; cardscope; cardreview).
secdeva_test_expect(override, "ok").
secdeva_test_expect(noversion, "ok").
secdeva_test_expect(openscope, "notOk").
secdeva_test_expect(notrequired, "ok").
secdeva_test_expect(target, "ok").
secdeva_test_expect(noseverity, "notOk").
secdeva_test_expect(emptyseverity, "notOk").
secdeva_test_expect(unrated, "notOk").
secdeva_test_expect(scopechecks, "ok").
secdeva_test_expect(childprogress, "open").

secdeva_test_failure(S, @concatenate("the assessment of the release is not ", Expected)) :-
    secdeva_test_expect(S, Expected),
    not field((S, release), "base/fieldTypes/assessment", Expected).

secdeva_test_failure(S, "the assessment of the release has several values") :-
    secdeva_test_scenario(S), S != archived,
    #count { A : field((S, release), "base/fieldTypes/assessment", A) } != 1.

secdeva_test_failure(S, "the assessment explanation of the release has several values") :-
    secdeva_test_scenario(S), S != archived,
    #count { E : field((S, release), "base/fieldTypes/assessmentExplanation", E) } != 1.

% The explanation names the part that blocks.
secdeva_test_explains(control, "The security work of the project blocks the release. Internal controls at the required adoption step that are not OK: 1.").
secdeva_test_explains(requirement, "The security work of the project blocks the release. Security requirements that are not OK: 1.").
secdeva_test_explains(issue, "The security work of the project blocks the release. Security issues that are not closed and cannot be deferred: 3.").
secdeva_test_explains(noseverity, "The security work of the project blocks the release. Security issues that are not closed and cannot be deferred: 2.").
secdeva_test_explains(emptyseverity, "The security work of the project blocks the release. Security issues that are not closed and cannot be deferred: 1.").
secdeva_test_explains(openscope, "The security work of the project blocks the release. Internal controls at the required adoption step that are not OK: 1.").
secdeva_test_explains(released, "The release review has passed and the release notes have been approved").
secdeva_test_explains(noclass, "The release card is not complete. Set the classification of the release.").
secdeva_test_explains(nofields, "The release card is not complete. Set the owner and the classification of the release.").
secdeva_test_explains(cardscope, "The release card is not complete. Set the classification of the release.").
secdeva_test_explains(cardreview, "The release review or the release notes are not in an acceptable state").
secdeva_test_explains(releasedowner, "The release card is not complete. Policy checks of the release that fail: 1.").
secdeva_test_explains(childprogress, "A card of the release is not completed yet, for example the release review or the release notes").

secdeva_test_failure(S, @concatenate("the explanation is not: ", Text)) :-
    secdeva_test_explains(S, Text),
    not field((S, release), "base/fieldTypes/assessmentExplanation", Text).

% The release is denied unless it is OK; the override allows it.
secdeva_test_failure(S, "the Release transition is not denied") :-
    secdeva_test_expect(S, "notOk"),
    not transitionDenied((S, release), "Release", _).

secdeva_test_failure(override, "the Release transition is denied after an explained override") :-
    transitionDenied((override, release), "Release", _).

% A blocking issue fails a policy check of the release. A deferred issue within
% the threshold is a notification. A closed issue is left out.
% Two issues with the same title are two policy checks: the title names the card.
secdeva_test_failure(issue, @concatenate("no policy check failure for the blocking issue ", Issue)) :-
    Issue = ((issue, high); (issue, high2)),
    not policyCheckFailure((issue, release), "Release", @concatenate("Security issue blocks the release: High issue (", Issue, ")"), _).

secdeva_test_failure(issue, "no policy check failure for the deferred high issue") :-
    not policyCheckFailure((issue, release), "Release", @concatenate("Security issue blocks the release: Deferred high issue (", (issue, deferredHigh), ")"), _).

secdeva_test_failure(S, @concatenate("a notification for the issue that is not deferred within the threshold: ", Issue)) :-
    Issue = ((pass, low); (issue, deferredHigh)), Issue = (S, _),
    field(Issue, "title", Title),
    notification((S, release), "Release", @concatenate("Deferred security issue: ", Title, " (", Issue, ")"), _).

% Without a deferrable severity, the policy check says why the issue blocks,
% and there is no notification for the deferred issue.
secdeva_test_failure(S, "no policy check failure for the deferred low issue without a deferrable severity") :-
    S = (noseverity; emptyseverity),
    not policyCheckFailure((S, release), "Release", @concatenate("Security issue blocks the release: Deferred low issue (", (S, deferredLow), ")"), "The security issue \"Deferred low issue\" is not closed, and the security issue register has no deferrable severity, so no issue can be deferred. Fix the issue before the release, or override the assessment of the release and explain why.").

secdeva_test_failure(S, "a notification for the deferred issue without a deferrable severity") :-
    S = (noseverity; emptyseverity),
    notification((S, release), "Release", @concatenate("Deferred security issue: Deferred low issue (", (S, deferredLow), ")"), _).

secdeva_test_failure(unrated, @concatenate("no policy check failure for the issue without a severity: ", Issue)) :-
    Issue = ((unrated, new); (unrated, open); (unrated, empty)),
    field(Issue, "title", Title),
    not policyCheckFailure((unrated, release), "Release", @concatenate("Security issue blocks the release: ", Title, " (", Issue, ")"), @concatenate("The security issue \"", Title, "\" is not closed, and its severity is not set, so it cannot be deferred. Fix the issue before the release, or override the assessment of the release and explain why.")).

secdeva_test_failure(noseverity, "the unrated issue blocks for more than one reason") :-
    #count { Reason : secdeva_projectBlockingIssue((noseverity, project), (noseverity, unrated), Reason) } != 1.

% The fixtures are real: the policy checks of the controls fail. The gate
% check shows them as skipped cases, because only the assessment of a card in
% the required scope decides.
secdeva_test_failure(scopechecks, "the control not needed has no failing policy check") :-
    not policyCheckFailure((scopechecks, notNeeded), "Activity", "Justification missing", _, _).

secdeva_test_failure(scopechecks, "the overridden control has no failing policy check") :-
    not policyCheckFailure((scopechecks, overridden), "Activity", "Assessment explanation not given for overridden assessment", _, _).

secdeva_test_failure(scopechecks, @concatenate("not in the gate scope: ", Part)) :-
    Part = (notNeeded; overridden),
    not base_gateRequiredScope((scopechecks, release), (scopechecks, Part)).

secdeva_test_failure(issue, "the policy check does not give the deferrable severity") :-
    not policyCheckFailure((issue, release), "Release", @concatenate("Security issue blocks the release: High issue (", (issue, high), ")"), "The security issue \"High issue\" is not closed, and its severity is not Medium or lower. Fix the issue before the release, or override the assessment of the release and explain why.").

secdeva_test_failure(pass, "no notification for the deferred issue") :-
    not notification((pass, release), "Release", @concatenate("Deferred security issue: Deferred issue (", (pass, deferred), ")"), _).

secdeva_test_failure(pass, "the closed issue is in the scope") :-
    secdeva_releaseIssue((pass, release), (pass, closed)).

secdeva_test_failure(S, "a policy check of the release fails") :-
    S = (pass; released; override; noversion; noclass; nofields),
    base_policyCheckFailure((S, release), _, _, _).

% releasedowner: the ismsa check fails, and so does the check of a release
% that has been made although it is not ready.
secdeva_test_failure(releasedowner, "the released release without an owner has no failing ismsa check") :-
    not base_policyCheckFailure((releasedowner, release), "ISMS", "Owner is a required field", _).
secdeva_test_failure(releasedowner, "the released release without an owner is not reported as not ready") :-
    not base_policyCheckFailure((releasedowner, release), "Release", "The release has been made although it is not ready", _).

% The released release keeps the narrow scope: no controls.
secdeva_test_failure(released, "the released release has the wide scope") :-
    secdeva_releaseScopeControl((released, release), _).

% The gate for CI/CD pipelines.
secdeva_test_failure(S, "no gate with the version") :-
    secdeva_test_scenario(S), S != noversion, S != archived,
    not base_gateInstance((S, release), "secdeva_gate_release", "1.0.0").

secdeva_test_failure(noversion, "a gate without a version") :-
    base_gateInstance((noversion, release), _, _).

% An archived release is not a gate, and has no identifier.
secdeva_test_failure(archived, "the archived release is a gate") :-
    base_gateInstance((archived, release), _, _).

secdeva_test_failure(archived, "the archived release has an identifier") :-
    field((archived, release), "secdeva/fieldTypes/releaseIdentifier", _).

% The release identifier is the name of the project and the version. It is an
% instance name of the gate, and of no other gate.
secdeva_test_failure(S, "no release identifier") :-
    S = (pass; released),
    not field((S, release), "secdeva/fieldTypes/releaseIdentifier", @concatenate("Project ", S, "/1.0.0")).

secdeva_test_failure(S, "no gate with the release identifier") :-
    S = (pass; released),
    not base_gateInstance((S, release), "secdeva_gate_release", @concatenate("Project ", S, "/1.0.0")).

secdeva_test_failure(S, "the release identifier is an instance name of several gates") :-
    S = (pass; released),
    #count { G : base_gateInstance(G, "secdeva_gate_release", @concatenate("Project ", S, "/1.0.0")) } != 1.

% The gate type has a display name.
secdeva_test_failure(pass, "the gate type has no display name") :-
    not base_gateType("secdeva_gate_release", "Release check").

% The other releases have the same version: the notification gives the identifier.
secdeva_test_failure(pass, "no notification for the shared version") :-
    not notification((pass, release), "Release", "Another release has the same version", "Another release in this Cyberismo project has the version or the release identifier 1.0.0. A CI/CD pipeline must find this release by its release identifier: Project pass/1.0.0.").

secdeva_test_failure(released, "a notification for the shared version of a Released release") :-
    notification((released, release), "Release", "Another release has the same version", _).

% A Draft release whose version no other release has: no notification.
secdeva_test_card((pass, unique), "secdeva/cardTypes/release", "Unique release").
field((pass, unique), "workflowState", "Draft").
field((pass, unique), "secdeva/fieldTypes/version", "9.9.9").

secdeva_test_failure(pass, "a notification for a version that no other release has") :-
    notification((pass, unique), "Release", "Another release has the same version", _).

% A release whose version is the release identifier of another release: the
% version is shared, so the pipeline uses the release identifier, which is unique.
secdeva_test_card((notrequired, alias), "secdeva/cardTypes/release", "Alias release").
field((notrequired, alias), "workflowState", "Draft").
field((notrequired, alias), "secdeva/fieldTypes/version", "Project pass/1.0.0").

secdeva_test_failure(notrequired, "the version that is the identifier of another release is not shared") :-
    not secdeva_releaseVersionShared((notrequired, alias)).

secdeva_test_failure(notrequired, "no notification for the version that is the identifier of another release") :-
    not notification((notrequired, alias), "Release", "Another release has the same version", _).

secdeva_test_failure(notrequired, "the version that is the identifier of another release is an instance name") :-
    base_gateInstance((notrequired, alias), _, "Project pass/1.0.0").

secdeva_test_failure(notrequired, "the identifier of the alias release is not unique") :-
    #count { G : base_gateInstance(G, "secdeva_gate_release", "Project notrequired/Project pass/1.0.0") } != 1.

% Two releases with the same release identifier: the project "Mobile" with the
% version "app/1.0", and the project "Mobile/app" with the version "1.0". The
% project "Other" has releases with these versions too, so the versions are
% shared, and a pipeline cannot find the first two releases. The releases of
% "Other" have unique identifiers.
secdeva_test_clash(mobile, "Mobile", "app/1.0").
secdeva_test_clash(mobileApp, "Mobile/app", "1.0").
secdeva_test_clash(other, "Other", "app/1.0").
% The projects "Solo" and "Solo/x" share the identifier "Solo/x/2.0", but their
% versions are unique, so a pipeline finds each release by its version.
secdeva_test_clash(solo, "Solo", "x/2.0").
secdeva_test_clash(soloX, "Solo/x", "2.0").
secdeva_test_card((C, project), "secdeva/cardTypes/project2", Title) :- secdeva_test_clash(C, Title, _).
secdeva_test_card((C, release), "secdeva/cardTypes/release", "Release") :- secdeva_test_clash(C, _, _).
field((C, release), "workflowState", "Draft") :- secdeva_test_clash(C, _, _).
field((C, release), "secdeva/fieldTypes/version", Version) :- secdeva_test_clash(C, _, Version).
secdeva_test_card((other, release2), "secdeva/cardTypes/release", "Release 2").
field((other, release2), "workflowState", "Draft").
field((other, release2), "secdeva/fieldTypes/version", "1.0").

secdeva_test_failure(C, "the release with a shared version and identifier is findable") :-
    C = (mobile; mobileApp),
    not secdeva_releaseUnfindable((C, release)).

secdeva_test_failure(C, "no notification for the release that CI cannot find") :-
    C = (mobile; mobileApp),
    not notification((C, release), "Release", "CI cannot find this release", _).

secdeva_test_failure(C, "a release with a unique version is not findable") :-
    C = (solo; soloX),
    secdeva_releaseUnfindable((C, release)).

secdeva_test_failure(other, "a release with a unique identifier is not findable") :-
    Release = ((other, release); (other, release2)),
    secdeva_releaseUnfindable(Release).

secdeva_test_failure(mobile, "the identifier Mobile/app/1.0 is not on two releases") :-
    #count { R : secdeva_releaseIdentifier(R, "Mobile/app/1.0") } != 2.

secdeva_test_failure(noversion, "no notification for the missing version") :-
    not notification((noversion, release), "Release", "CI cannot find this release", _).

secdeva_test_failure(pass, "a notification for the version of a release that has one") :-
    notification((pass, release), "Release", "CI cannot find this release", _).

secdeva_test_scopeExpected(pass, (review; notes; extra; control; controlNa; requirement)).
secdeva_test_scopeExpected(released, (review; notes)).
secdeva_test_scopeExpected(notrequired, (review; notes; requirement)).
secdeva_test_scopeExpected(target, (review; notes; control; requirement)).

secdeva_test_failure(S, @concatenate("not in the gate scope: ", Part)) :-
    secdeva_test_scopeExpected(S, Part),
    not base_gateRequiredScope((S, release), (S, Part)).

secdeva_test_failure(S, @concatenate("in the gate scope: ", Card)) :-
    secdeva_test_scenario(S), S = (pass; released; notrequired; target),
    base_gateRequiredScope((S, release), Card),
    Card = (S, Part),
    not secdeva_test_scopeExpected(S, Part).

% The controls above the required adoption step are the advisory scope of a Draft
% release: listed, not blocking.
secdeva_test_targetExpected(notrequired, control).
secdeva_test_targetExpected(target, control2).

secdeva_test_failure(S, @concatenate("not in the advisory scope: ", Part)) :-
    secdeva_test_targetExpected(S, Part),
    not base_gateAdvisoryScope((S, release), (S, Part)).

secdeva_test_failure(S, @concatenate("in the advisory scope: ", Card)) :-
    secdeva_test_scenario(S),
    base_gateAdvisoryScope((S, release), Card),
    Card = (S, Part),
    not secdeva_test_targetExpected(S, Part).

% The security check of a project.
secdeva_test_projectExpect(S, "ok") :- S = (pass; notrequired; target; noversion; archived; scopechecks; childprogress; noclass; nofields; releasedowner; cardreview).
secdeva_test_projectExpect(S, "notOk") :- S = (control; requirement; issue; released; override; openscope; noseverity; emptyseverity; unrated; notarget; cardscope).

% notarget: the policy check of the project fails, and the explanation counts it.
secdeva_test_failure(notarget, "the project without a target step has no failing policy check") :-
    not policyCheckFailure((notarget, project), "Secure development", "Target adoption step is a required field", _, _).

secdeva_test_failure(notarget, "the security check explanation does not count the policy check") :-
    not field((notarget, project), "base/fieldTypes/assessmentExplanation", "The security work of the project is not in order. Policy checks of the project that fail: 1.").

% A blocking issue is a "Security check" policy check of the project: it is
% counted once, as an issue, and not as a failing policy check.
secdeva_test_failure(issue, "the security check explanation counts the issues twice") :-
    not field((issue, project), "base/fieldTypes/assessmentExplanation", "The security work of the project is not in order. Security issues that are not closed and cannot be deferred: 3.").

secdeva_test_failure(S, @concatenate("the security check of the project is not ", Expected)) :-
    secdeva_test_projectExpect(S, Expected),
    not field((S, project), "base/fieldTypes/assessment", Expected).

secdeva_test_failure(S, "the security check of the project has several values") :-
    secdeva_test_scenario(S),
    #count { A : field((S, project), "base/fieldTypes/assessment", A) } != 1.

secdeva_test_failure(control, "the security check explanation does not name the control") :-
    not field((control, project), "base/fieldTypes/assessmentExplanation", "The security work of the project is not in order. Internal controls at the required adoption step that are not OK: 1.").

secdeva_test_failure(S, "no project gate with the title") :-
    secdeva_test_scenario(S),
    not base_gateInstance((S, project), "secdeva_gate_project", @concatenate("Project ", S)).

secdeva_test_failure(pass, "the project gate type has no display name") :-
    not base_gateType("secdeva_gate_project", "Security project check").

% The scope of the project: no releases.
secdeva_test_projectScopeExpected(pass, (control; controlNa; requirement)).
secdeva_test_projectScopeExpected(notrequired, requirement).
secdeva_test_projectScopeExpected(target, (control; requirement)).

secdeva_test_failure(S, @concatenate("not in the project scope: ", Part)) :-
    secdeva_test_projectScopeExpected(S, Part),
    not base_gateRequiredScope((S, project), (S, Part)).

secdeva_test_failure(S, @concatenate("in the project scope: ", Card)) :-
    S = (pass; notrequired; target),
    base_gateRequiredScope((S, project), Card),
    Card = (S, Part),
    not secdeva_test_projectScopeExpected(S, Part).

secdeva_test_failure(target, "the control at step 2 is not in the advisory scope of the project") :-
    not base_gateAdvisoryScope((target, project), (target, control2)).

secdeva_test_failure(issue, "no policy check failure on the project for the blocking issue") :-
    not policyCheckFailure((issue, project), "Security check", @concatenate("Security issue is open: High issue (", (issue, high), ")"), _).

secdeva_test_failure(pass, "no notification on the project for the deferred issue") :-
    not notification((pass, project), "Security check", @concatenate("Deferred security issue: Deferred issue (", (pass, deferred), ")"), _).

secdeva_test_failure(issue, "a notification on the project for the deferred high issue") :-
    notification((issue, project), "Security check", @concatenate("Deferred security issue: Deferred high issue (", (issue, deferredHigh), ")"), _).

secdeva_test_failure(pass, "a policy check of the project fails for an issue") :-
    policyCheckFailure((pass, project), "Security check", _, _).

% A required step above the target step gives a notification.
secdeva_test_failure(above, "no notification for the required step above the target step") :-
    not notification((above, project), "Secure development", "The required adoption step is above the target adoption step", _).

secdeva_test_failure(pass, "a notification for the required step") :-
    notification((pass, project), "Secure development", "The required adoption step is above the target adoption step", _).

% The Release transition stores the explanation, and users cannot edit it.
secdeva_test_failure(pass, "the Release transition does not store the explanation") :-
    not onTransitionSetField((pass, release), "Release", (pass, release), "secdeva/fieldTypes/releaseAssessmentExplanation", "The release review has passed and the release notes have been approved").

% The field is open only on a Released card without a stored explanation, so
% that the change of the Release transition is allowed. Core checks it after
% the card has moved to Released.
secdeva_test_failure(pass, "the explanation at release can be edited on a Draft release") :-
    not editingFieldDenied((pass, release), "secdeva/fieldTypes/releaseAssessmentExplanation", _).

secdeva_test_failure(released, "the Release transition cannot store the explanation") :-
    editingFieldDenied((released, release), "secdeva/fieldTypes/releaseAssessmentExplanation", _).

field((override, stored), "cardType", "secdeva/cardTypes/release").
field((override, stored), "container", "project").
field((override, stored), "workflowState", "Released").
field((override, stored), "secdeva/fieldTypes/releaseAssessmentExplanation", "Stored").

secdeva_test_failure(override, "the stored explanation can be edited") :-
    not editingFieldDenied((override, stored), "secdeva/fieldTypes/releaseAssessmentExplanation", _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).
